<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('health_documents', function (Blueprint $table) {
            $table->id();
            $table->foreignId('pet_id')->constrained()->cascadeOnDelete();
            $table->string('kind', 16);            // vaccination | checkup | other
            $table->string('name');
            $table->string('type');
            $table->date('issued_on');
            $table->string('issuer');
            $table->string('vet_name')->nullable();
            $table->string('vaccine')->nullable();
            $table->string('dose_dates')->nullable();
            $table->string('next_due')->nullable();
            $table->text('findings')->nullable();
            $table->string('file_path')->nullable(); // Laravel Storage (disk local = privat)
            $table->string('status', 32)->default('document_reviewed');
            $table->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('health_documents');
    }
};
