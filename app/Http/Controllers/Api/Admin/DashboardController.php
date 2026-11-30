<?php

namespace App\Http\Controllers\Api\Admin;

use App\Http\Controllers\Controller;
use App\Models\PendingOperation;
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

        $scanStats = Scan::query()->selectRaw(
            'COUNT(*) as total, COALESCE(SUM(CASE WHEN created_at >= ? THEN 1 ELSE 0 END), 0) as scans_7d, COALESCE(SUM(CASE WHEN status = ? THEN 1 ELSE 0 END), 0) as failed',
            [$sevenDaysAgo, Scan::FAILED],
        )->first();
        $userStats = User::query()->selectRaw(
            'COUNT(*) as total, COALESCE(SUM(CASE WHEN created_at >= ? THEN 1 ELSE 0 END), 0) as new_7d',
            [$sevenDaysAgo],
        )->first();

        $top = ScanResult::query()->join('diseases', 'diseases.id', '=', 'scan_results.disease_id')
            ->groupBy('diseases.name')->orderByDesc(DB::raw('count(*)'))->limit(8)
            ->get(['diseases.name', DB::raw('count(*) as count')])->map(fn ($r) => ['name' => $r->name, 'count' => (int) $r->count]);

        return ApiResponse::ok([
            'users_total' => (int) $userStats->total,
            'users_new_7d' => (int) $userStats->new_7d,
            'scans_total' => (int) $scanStats->total,
            'scans_7d' => (int) $scanStats->scans_7d,
            'scans_failed' => (int) $scanStats->failed,
            // Logical bytes: each photo counted once regardless of replicas.
            'storage_used_bytes' => (int) StoredFile::where('status', StoredFile::AVAILABLE)->sum('size_bytes'),
            'pending_operations' => PendingOperation::whereIn('status', ['pending', 'processing', 'failed'])->count(),
            'failed_jobs' => Schema::hasTable('failed_jobs') ? DB::table('failed_jobs')->count() : 0,
            'scans_by_day' => $byDay,
            'top_diseases' => $top,
            'services' => $health->latestChecks(),
        ]);
    }
}
