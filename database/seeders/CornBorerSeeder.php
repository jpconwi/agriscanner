<?php

namespace Database\Seeders;

use App\Models\Crop;
use App\Models\Disease;
use Illuminate\Database\Seeder;

/** Adds the corn-specific borer reference without reseeding or overwriting other reference entries. */
class CornBorerSeeder extends Seeder
{
    public function run(): void
    {
        $crop = Crop::firstOrCreate(
            ['name' => 'Corn'],
            ['scientific_name' => 'Zea mays', 'description' => 'Maize / corn.'],
        );

        $disease = Disease::updateOrCreate(
            ['crop_id' => $crop->id, 'slug' => 'corn-borer'],
            [
                'name' => 'Corn borer',
                'description' => 'Asian corn borer (Ostrinia furnacalis) larvae tunnel into corn stalks and may leave frass at entry holes.',
                'severity' => 'high',
                'follow_up' => 'Inspect several areas of the field and check whether stalk holes, frass, wilting or broken stalks are increasing. Ask your Municipal Agriculture Office for local advice.',
            ],
        );

        $disease->syncReference(
            [
                'Holes and tunnels in stalks, leaf sheaths, tassels or ears',
                'Sawdust-like frass around stalk entry holes',
                'Wilting or drying above a tunnel, or weakened and broken stalks',
            ],
            [
                'Warm growing conditions and overlapping or staggered corn crops can support continued pest generations',
                'Infested stalk residues can shelter larvae between crops',
            ],
            [
                'Inspect stalks and leaf sheaths; where practical, remove and destroy egg masses and young larvae before they enter stalks',
                'After harvest, remove or incorporate infested stalk residues and conserve natural enemies such as Trichogramma wasps',
            ],
            [
                'Coordinate planting dates with nearby farms where practical',
                'Use locally recommended resistant varieties and rotate crops',
                'Remove volunteer corn and infested residues after harvest',
            ],
        );
    }
}
