<?php

namespace App\Http\Controllers\Api\Admin;

use App\Http\Controllers\Controller;
use App\Http\Resources\PetResource;
use App\Models\Pet;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Storage;

/** Unggah foto katalog hewan ke Laravel Storage (disk public). */
class PetAdminController extends Controller
{
    private const FIELDS = [
        'photo' => 'photo_path',
        'featured_photo' => 'featured_photo_path',
        'card_photo' => 'card_photo_path',
    ];

    public function photos(Request $request, Pet $pet)
    {
        $max = config('pawmily.max_upload_kb');
        $request->validate([
            'photo' => ['sometimes', 'image', 'mimes:jpg,jpeg,png,webp', "max:$max"],
            'featured_photo' => ['sometimes', 'image', 'mimes:jpg,jpeg,png,webp', "max:$max"],
            'card_photo' => ['sometimes', 'image', 'mimes:jpg,jpeg,png,webp', "max:$max"],
            'hero_color' => ['sometimes', 'nullable', 'regex:/^#[0-9A-Fa-f]{6}$/'],
        ]);

        $data = [];
        foreach (self::FIELDS as $input => $column) {
            if ($request->hasFile($input)) {
                if ($pet->{$column}) {
                    Storage::disk('public')->delete($pet->{$column});
                }
                $data[$column] = $request->file($input)->store("pets/{$pet->slug}", 'public');
            }
        }
        if ($request->has('hero_color')) {
            $data['hero_color'] = $request->input('hero_color');
        }
        $pet->update($data);

        return new PetResource($pet->refresh()->load('shelter'));
    }
}
