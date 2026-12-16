<?php

use App\Http\Controllers\Api\Admin\ApplicationAdminController;
use App\Http\Controllers\Api\Admin\HandoverAdminController;
use App\Http\Controllers\Api\Admin\PaymentAdminController;
use App\Http\Controllers\Api\Admin\PetAdminController;
use App\Http\Controllers\Api\Admin\PickupAdminController;
use App\Http\Controllers\Api\ApplicationController;
use App\Http\Controllers\Api\ArticleController;
use App\Http\Controllers\Api\AuthController;
use App\Http\Controllers\Api\CertificateController;
use App\Http\Controllers\Api\FavoriteController;
use App\Http\Controllers\Api\FollowUpController;
use App\Http\Controllers\Api\MediaController;
use App\Http\Controllers\Api\NotificationController;
use App\Http\Controllers\Api\PaymentController;
use App\Http\Controllers\Api\PetController;
use App\Http\Controllers\Api\PickupController;
use Illuminate\Support\Facades\Route;

Route::post('/register', [AuthController::class, 'register'])->middleware('throttle:10,1');
Route::post('/login', [AuthController::class, 'login'])->middleware('throttle:10,1');

// Foto hewan & profil (publik, tanpa login) agar bisa dimuat sebagai gambar.
Route::get('/media/{path}', [MediaController::class, 'show'])->where('path', '.+');

Route::middleware('auth:sanctum')->group(function () {
    // Akun
    Route::post('/logout', [AuthController::class, 'logout']);
    Route::get('/me', [AuthController::class, 'me']);
    Route::post('/me', [AuthController::class, 'update']); // multipart (foto) -> POST

    // Hewan
    Route::get('/pets', [PetController::class, 'index']);
    Route::get('/pets/{pet}', [PetController::class, 'show']);
    Route::get('/pets/{pet}/costs', [PetController::class, 'costs']);
    Route::get('/pets/{pet}/health-record', [PetController::class, 'healthRecord']);
    Route::get('/pets/{pet}/documents', [PetController::class, 'documents']);
    Route::get('/health-documents/{document}/file', [PetController::class, 'documentFile']);

    // Favorit
    Route::get('/favorites', [FavoriteController::class, 'index']);
    Route::post('/pets/{pet}/favorite', [FavoriteController::class, 'store']);
    Route::delete('/pets/{pet}/favorite', [FavoriteController::class, 'destroy']);

    // Pengajuan adopsi
    Route::get('/applications', [ApplicationController::class, 'index']);
    Route::post('/applications', [ApplicationController::class, 'store']);
    Route::get('/applications/{id}', [ApplicationController::class, 'show']);
    Route::post('/applications/{id}/cancel', [ApplicationController::class, 'cancel']);

    // Pembayaran, pengambilan, sertifikat
    Route::get('/applications/{id}/payment', [PaymentController::class, 'show']);
    Route::post('/applications/{id}/payment/proofs', [PaymentController::class, 'uploadProof'])->middleware('throttle:20,1');
    Route::get('/payments/{payment}/proofs/{proof}/file', [PaymentController::class, 'proofFile']);
    Route::get('/applications/{id}/pickup', [PickupController::class, 'show']);
    Route::get('/applications/{id}/certificate', [CertificateController::class, 'show']);

    // Follow-up
    Route::get('/applications/{id}/follow-ups', [FollowUpController::class, 'index']);
    Route::post('/applications/{id}/follow-ups', [FollowUpController::class, 'store']);
    Route::get('/applications/{id}/follow-ups/{report}/photo', [FollowUpController::class, 'photo']);

    // Notifikasi
    Route::get('/notifications', [NotificationController::class, 'index']);
    Route::get('/notifications/unread-count', [NotificationController::class, 'unreadCount']);
    Route::post('/notifications/read-all', [NotificationController::class, 'readAll']);
    Route::post('/notifications/{id}/read', [NotificationController::class, 'read']);

    // Artikel
    Route::get('/articles', [ArticleController::class, 'index']);
    Route::get('/articles/{article}', [ArticleController::class, 'show']);

    // Admin (sistem internal; tidak ada dashboard shelter di aplikasi adopter)
    Route::prefix('admin')->middleware('role:admin')->group(function () {
        Route::get('/applications', [ApplicationAdminController::class, 'index']);
        Route::get('/applications/{id}', [ApplicationAdminController::class, 'show']);
        Route::post('/applications/{id}/status', [ApplicationAdminController::class, 'updateStatus']);
        Route::post('/applications/{id}/pickup', [PickupAdminController::class, 'store']);
        Route::post('/applications/{id}/handover', [HandoverAdminController::class, 'store']);

        Route::post('/pets/{pet}/photos', [PetAdminController::class, 'photos']);

        Route::get('/payments', [PaymentAdminController::class, 'index']);
        Route::post('/payments/{payment}/verify', [PaymentAdminController::class, 'verify']);
        Route::get('/payments/{payment}/proofs/{proof}/file', [PaymentAdminController::class, 'proofFile']);
    });
});
