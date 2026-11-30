<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    /**
     * Run the migrations.
     */
    public function up(): void
{
    Schema::create('fpa_pesticides', function (Blueprint $table) {
        $table->id();
        $table->string('company')->nullable();
        $table->string('active_ingredient')->index();
        $table->string('product_name')->index();
        $table->string('concentration')->nullable();
        $table->string('formulation_type')->nullable();
        $table->string('use_type')->nullable()->index();
        $table->string('toxicity_category', 16)->nullable();
        $table->string('registration_no')->nullable();
        $table->string('expiry_date')->nullable();
        $table->string('mode_of_entry')->nullable();
        $table->text('crops');
        $table->text('target_pests');
        $table->text('recommended_rate')->nullable();
        $table->string('mrl')->nullable();
        $table->text('phi')->nullable();
        $table->text('re_entry_period')->nullable();
        $table->timestamps();
    });
}


    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('fpa_pesticides');
    }
};
