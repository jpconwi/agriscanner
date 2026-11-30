<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        if (DB::connection()->getDriverName() !== 'pgsql') {
            return;
        }

        DB::statement('CREATE EXTENSION IF NOT EXISTS pg_trgm');
        DB::statement('CREATE INDEX IF NOT EXISTS fpa_pesticides_crops_trgm_idx ON fpa_pesticides USING gin (crops gin_trgm_ops)');
        DB::statement('CREATE INDEX IF NOT EXISTS fpa_pesticides_target_pests_trgm_idx ON fpa_pesticides USING gin (target_pests gin_trgm_ops)');
    }

    public function down(): void
    {
        if (DB::connection()->getDriverName() !== 'pgsql') {
            return;
        }

        DB::statement('DROP INDEX IF EXISTS fpa_pesticides_crops_trgm_idx');
        DB::statement('DROP INDEX IF EXISTS fpa_pesticides_target_pests_trgm_idx');
    }
};
