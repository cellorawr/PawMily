<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use Illuminate\Support\Facades\Storage;

/**
 * Melayani foto hewan dan foto profil dari Laravel Storage (disk public)
 * lewat /api/media/..., sehingga ikut aturan CORS API dan bisa dimuat dari
 * Flutter Web. Dokumen dan bukti transfer TIDAK lewat sini (privat).
 */
class MediaController extends Controller
{
    private const ALLOWED = ['pets/', 'profile-photos/'];

    public function show(string $path)
    {
        $ok = collect(self::ALLOWED)->contains(fn ($p) => str_starts_with($path, $p));
        abort_unless($ok && ! str_contains($path, '..'), 404);

        $disk = Storage::disk('public');
        abort_unless($disk->exists($path), 404);

        return $disk->response($path, null, ['Cache-Control' => 'public, max-age=86400']);
    }
}
