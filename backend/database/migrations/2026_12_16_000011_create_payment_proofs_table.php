<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('payment_proofs', function (Blueprint $table) {
            $table->id();
            $table->foreignId('payment_id')->constrained()->cascadeOnDelete();
            $table->string('path');                          // disk local (privat)
            $table->string('original_name')->nullable();
            $table->string('mime', 64)->nullable();
            $table->unsignedInteger('size')->default(0);
            $table->timestamp('uploaded_at')->useCurrent();  // riwayat tidak boleh ditimpa
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('payment_proofs');
    }
};
