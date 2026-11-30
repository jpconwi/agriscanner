<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;

class FpaPesticideSeeder extends Seeder
{
    private function clean(?string $value, int $maxLen = 250): string
    {
        $val = trim((string) $value);
        // Fix Windows-1252 / Latin-1 characters (like Ñ) so PostgreSQL UTF-8 accepts them
        if (!mb_check_encoding($val, 'UTF-8')) {
            $val = mb_convert_encoding($val, 'UTF-8', 'Windows-1252');
        }
        $val = iconv('UTF-8', 'UTF-8//IGNORE', $val) ?: '';
        return $maxLen > 0 ? Str::limit($val, $maxLen, '') : $val;
    }

    public function run(): void
    {
        $path = database_path('seeders/data/fpa_pesticides.csv');
        if (!file_exists($path)) {
            $this->command->error("CSV not found at: {$path}");
            return;
        }

        $handle = fopen($path, 'r');
        $headerFound = false;
        $batch = [];
        $count = 0;

        while (($row = fgetcsv($handle, 0, ',')) !== false) {
            if (!$headerFound) {
                $firstCol = preg_replace('/^\xEF\xBB\xBF/', '', (string) reset($row));
                if (str_contains(strtoupper($firstCol), 'NAME OF COMPANY')) {
                    $headerFound = true;
                }
                continue;
            }

            if (count($row) < 12) {
                continue;
            }

            $cols = array_slice(array_pad($row, 16, ''), 0, 16);
            list(
                $company,
                $activeIngredient,
                $productName,
                $concentration,
                $formulationType,
                $useType,
                $toxicityCategory,
                $registrationNo,
                $expiryDate,
                $modeOfEntry,
                $crops,
                $pests,
                $recommendedRate,
                $mrl,
                $phi,
                $reEntryPeriod
            ) = $cols;

            $cleanProduct = $this->clean($productName, 250);
            $cleanCrops   = $this->clean($crops, 0);

            if ($cleanProduct === '' || $cleanProduct === '-' || $cleanCrops === '' || $cleanCrops === '-') {
                continue;
            }

            $batch[] = [
                'company'           => $this->clean($company, 250),
                'active_ingredient' => $this->clean($activeIngredient, 250),
                'product_name'      => $cleanProduct,
                'concentration'     => $this->clean($concentration, 250),
                'formulation_type'  => $this->clean($formulationType, 250),
                'use_type'          => strtoupper($this->clean($useType, 250)),
                'toxicity_category' => $this->clean($toxicityCategory, 16),
                'registration_no'   => $this->clean($registrationNo, 250),
                'expiry_date'       => $this->clean($expiryDate, 250),
                'mode_of_entry'     => $this->clean($modeOfEntry, 250),
                'crops'             => $cleanCrops,
                'target_pests'      => $this->clean($pests, 0),
                'recommended_rate'  => $this->clean($recommendedRate, 0),
                'mrl'               => $this->clean($mrl, 250),
                'phi'               => $this->clean($phi, 0),
                're_entry_period'   => $this->clean($reEntryPeriod, 0),
                'created_at'        => now(),
                'updated_at'        => now(),
            ];

            if (count($batch) >= 200) {
                DB::table('fpa_pesticides')->insert($batch);
                $count += count($batch);
                $batch = [];
            }
        }

        if (!empty($batch)) {
            DB::table('fpa_pesticides')->insert($batch);
            $count += count($batch);
        }

        fclose($handle);
        $this->command->info("Successfully imported {$count} FPA registered pesticides into Neon PostgreSQL!");
    }
}
