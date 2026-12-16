<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('adoption_costs', function (Blueprint $table) {
            $table->id();
            $table->foreignId('pet_id')->constrained()->cascadeOnDelete();
            $table->foreignId('health_document_id')->nullable()->constrained()->nullOnDelete(); // bukti pengeluaran
            $table->string('type', 16)->default('expense'); // expense | donation (donasi khusus mengurangi total)
            $table->string('name');
            $table->string('date_label')->nullable();       // mis. "12 Sep & 10 Oct 2026"
            $table->unsignedBigInteger('amount');
            $table->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('adoption_costs');
    }
};
