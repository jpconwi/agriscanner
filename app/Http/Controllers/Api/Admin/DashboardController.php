<?php

namespace App\Http\Controllers\Api\Admin;

use App\Http\Controllers\Controller;
use App\Models\Scan;
use App\Models\ScanResult;
use App\Models\StoredFile;
use App\Models\User;
use App\Services\Health\SystemHealthService;
use App\Support\ApiResponse;
use Illuminate\Http\JsonResponse;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

class DashboardController extends Controller
{
    public function __invoke(SystemHealthService $health): JsonResponse
    {
        $now = now();
        $sevenDaysAgo = $now->copy()->subDays(7);
        $graphStart = $now->copy()->startOfDay()->subDays(13);
        $dailyCounts = Scan::query()
            ->selectRaw('DATE(created_at) as scan_day, COUNT(*) as scan_count')
            ->whereBetween('created_at', [$graphStart, $now])
            ->groupBy(DB::raw('DATE(created_at)'))
            ->pluck('scan_count', 'scan_day');
        $byDay = collect(range(13, 0))->map(function (int $d) use ($now, $dailyCounts) {
            $day = $now->copy()->startOfDay()->subDays($d);

            return ['label' => $day->format('M j'), 'count' => (int) $dailyCounts->get($day->toDateString(), 0)];
        })->values();

        // Aggregate dashboard counters in one database request instead of querying each table serially.
        $summary = DB::query()
            ->selectSub(Scan::query()->selectRaw('COUNT(*)'), 'scans_total')
            ->selectSub(Scan::query()->where('created_at', '>=', $sevenDaysAgo)->selectRaw('COUNT(*)'), 'scans_7d')
            ->selectSub(Scan::query()->where('status', Scan::FAILED)->selectRaw('COUNT(*)'), 'scans_failed')
            ->selectSub(User::query()->selectRaw('COUNT(*)'), 'users_total')
            ->selectSub(User::query()->where('created_at', '>=', $sevenDaysAgo)->selectRaw('COUNT(*)'), 'users_new_7d')
            ->selectSub(StoredFile::query()->where('status', StoredFile::AVAILABLE)->selectRaw('COALESCE(SUM(size_bytes), 0)'), 'storage_used_bytes')
            ->selectSub(\App\Models\PendingOperation::query()->whereIn('status', ['pending', 'processing', 'failed'])->selectRaw('COUNT(*)'), 'pending_operations')
            ->first();

        $top = ScanResult::query()->join('diseases', 'diseases.id', '=', 'scan_results.disease_id')
            ->groupBy('diseases.name')->orderByDesc(DB::raw('count(*)'))->limit(8)
            ->get(['diseases.name', DB::raw('count(*) as count')])->map(fn ($r) => ['name' => $r->name, 'count' => (int) $r->count]);

        return ApiResponse::ok([
            'users_total' => (int) $summary->users_total,
            'users_new_7d' => (int) $summary->users_new_7d,
            'scans_total' => (int) $summary->scans_total,
            'scans_7d' => (int) $summary->scans_7d,
            'scans_failed' => (int) $summary->scans_failed,
            // Logical bytes: each photo counted once regardless of replicas.
            'storage_used_bytes' => (int) $summary->storage_used_bytes,
            'pending_operations' => (int) $summary->pending_operations,
            'failed_jobs' => Schema::hasTable('failed_jobs') ? DB::table('failed_jobs')->count() : 0,
            'scans_by_day' => $byDay,
            'top_diseases' => $top,
            'services' => $health->latestChecks(),
        ]);
    }
}
