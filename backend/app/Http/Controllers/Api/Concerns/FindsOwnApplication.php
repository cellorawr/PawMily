<?php

namespace App\Http\Controllers\Api\Concerns;

use App\Models\AdoptionApplication;
use Illuminate\Http\Request;

trait FindsOwnApplication
{
    /** Pengguna hanya boleh mengakses pengajuannya sendiri (404 agar tidak membocorkan data). */
    protected function ownApplication(Request $request, int|string $id, array $with = []): AdoptionApplication
    {
        return AdoptionApplication::with($with)
            ->where('user_id', $request->user()->id)
            ->findOrFail($id);
    }
}
