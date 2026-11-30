<?php

namespace App\Services\Health;

use App\Models\AiProviderLog;
use App\Models\PendingOperation;
use App\Models\StoredFile;
use App\Models\StoredFileReplica;
use App\Models\SystemHealthCheck;
use App\Services\Ai\AiAnalysisService;
use App\Services\Storage\StorageManager;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;
use Throwable;

/** Runs and records health checks, and builds the admin monitoring views. */
class SystemHealthService
{
    public function __construct(
        private readonly DatabaseHealthService $db,
        private readonly StorageManager $storage,
        private readonly AiAnalysisService $ai,
    ) {
    }

    /** Runs every check and stores the results. Returns the fresh rows. */
    public function runAll(bool $probeExternal = true): array
    {
        $this->db->check('pgsql');
        if (config('agriscan.database.secondary_enabled')) {
            $this->db->check('pgsql_secondary');
        }

        foreach ($this->storage->all() as $store) {
            if (! $store->isConfigured()) {
                $this->save('storage_'.$store->name(), 'unconfigured', null, 'Not configured.');

                continue;
            }
            if (! $probeExternal) {
                continue;
            }
            $p = $store->probe();
            $this->save('storage_'.$store->name(), $p['ok'] ? 'healthy' : 'down', $p['latency_ms'], $p['message']);
        }

        foreach ($this->ai->all() as $provider) {
            if (! $provider->isConfigured()) {
                $this->save('ai_'.$provider->name(), 'unconfigured', null, 'Not configured or not authorised.');

                continue;
            }
            if (! $probeExternal) {
                continue;
            }
            $v = $provider->verify();
            $this->save('ai_'.$provider->name(), $v['status'] ?? ($v['ok'] ? 'healthy' : 'down'), null, $v['message'] ?? null);
        }

        return $this->latestChecks();
    }

    private function save(string $service, string $status, ?int $latency, ?string $message): void
    {
        try {
            SystemHealthCheck::create(['service' => $service, 'status' => $status, 'latency_ms' => $latency, 'message' => $message ? Str::limit($message, 480) : null, 'checked_at' => now()]);
        } catch (Throwable) {
            // primary database unavailable: nothing to persist to
        }
    }

    /** @return list<array<string, mixed>> newest check per service */
    public function latestChecks(): array
    {
        $ranked = SystemHealthCheck::query()
            ->select(['service', 'status', 'message', 'latency_ms', 'checked_at'])
            ->selectRaw('ROW_NUMBER() OVER (PARTITION BY service ORDER BY id DESC) as row_num');

        return DB::query()->fromSub($ranked, 'ranked_checks')
            ->where('row_num', 1)
            ->orderBy('service')
            ->get()
            ->map(fn ($c) => ['service' => $c->service, 'status' => $c->status, 'message' => $c->message, 'latency_ms' => $c->latency_ms, 'checked_at' => $c->checked_at ? \Illuminate\Support\Carbon::parse($c->checked_at)->toISOString() : null])
            ->all();
    }

    /** @return array<string, mixed> */
    public function aiReport(?array $checks = null): array
    {
        $since = now()->subDay();
        $availableProviders = $this->ai->all();
        $providerNames = array_map(fn ($p) => $p->name(), $availableProviders);
        $stats = AiProviderLog::query()
            ->whereIn('provider', $providerNames)
            ->where('created_at', '>=', $since)
            ->selectRaw(
                'provider, COUNT(*) as total, SUM(CASE WHEN outcome = ? THEN 1 ELSE 0 END) as successes, AVG(CASE WHEN outcome = ? THEN latency_ms END) as avg_latency_ms',
                ['success', 'success'],
            )
            ->groupBy('provider')
            ->get()
            ->keyBy('provider');
        $lastErrors = $this->latestProviderLogValues($providerNames, 'failure', 'error_category');
        $lastSuccesses = $this->latestProviderLogValues($providerNames, 'success', 'created_at');
        $latestStatuses = collect($checks ?? $this->latestChecks())->keyBy('service');

        $providers = [];
        foreach ($availableProviders as $p) {
            $providerStats = $stats->get($p->name());
            $total = (int) ($providerStats->total ?? 0);
            $ok = (int) ($providerStats->successes ?? 0);
            $last = $latestStatuses->get('ai_'.$p->name())['status'] ?? null;
            $providers[] = [
                'name' => $p->name(),
                'model' => $p->model(),
                'configured' => $p->isConfigured(),
                'status' => $p->isConfigured() ? ($last ?? 'unknown') : 'unconfigured',
                'requests_24h' => $total,
                'success_rate' => $total > 0 ? round($ok / $total, 3) : null,
                'avg_latency_ms' => $ok > 0 ? (int) round((float) $providerStats->avg_latency_ms) : null,
                'last_error_category' => $lastErrors->get($p->name()),
                'last_success_at' => $lastSuccesses->get($p->name()),
            ];
        }

        return ['chain' => array_map(fn ($p) => $p->name(), $this->ai->chain()), 'providers' => $providers];
    }

    /** @return array<string, mixed> */
    public function storageReport(): array
    {
        $providers = [];
        foreach ($this->storage->all() as $s) {
            $q = StoredFileReplica::where('provider', $s->name())->where('status', 'available');
            $bytes = (int) StoredFile::whereIn('id', (clone $q)->select('stored_file_id'))->sum('size_bytes');
            $providers[] = [
                'name' => $s->name(), 'label' => $s->label(), 'configured' => $s->isConfigured(),
                'status' => $s->isConfigured() ? ($this->latestStatus('storage_'.$s->name()) ?? 'unknown') : 'unconfigured',
                'object_count' => (clone $q)->count(), 'bytes' => $bytes, 'provider_limit_bytes' => $s->providerLimitBytes(),
            ];
        }

        return [
            'providers' => $providers,
            'logical_bytes' => (int) StoredFile::where('status', StoredFile::AVAILABLE)->sum('size_bytes'),
            'files_available' => StoredFile::where('status', StoredFile::AVAILABLE)->count(),
            'files_pending' => StoredFile::where('status', StoredFile::PENDING)->count(),
            'files_failed' => StoredFile::where('status', StoredFile::FAILED)->count(),
            'pending_operations' => PendingOperation::whereIn('status', ['pending', 'processing', 'failed'])->count(),
        ];
    }

    /** Return the newest matching log value per provider in one database round trip. */
    private function latestProviderLogValues(array $providers, string $outcome, string $valueColumn): \Illuminate\Support\Collection
    {
        $ranked = AiProviderLog::query()
            ->whereIn('provider', $providers)
            ->where('outcome', $outcome)
            ->select(['provider', $valueColumn])
            ->selectRaw('ROW_NUMBER() OVER (PARTITION BY provider ORDER BY created_at DESC, id DESC) as row_num');

        return DB::query()->fromSub($ranked, 'ranked_logs')
            ->where('row_num', 1)
            ->pluck($valueColumn, 'provider');
    }
}
