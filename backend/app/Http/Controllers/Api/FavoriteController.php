<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Resources\PetResource;
use App\Models\Pet;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class FavoriteController extends Controller
{
    public function index(Request $request)
    {
        return PetResource::collection(
            $request->user()->favoritePets()->published()->with('shelter')->latest('favorites.created_at')->get()
        );
    }

    public function store(Request $request, Pet $pet): JsonResponse
    {
        $request->user()->favoritePets()->syncWithoutDetaching([$pet->id]);

        return response()->json(['message' => 'Saved to favorites.'], 201);
    }

    public function destroy(Request $request, Pet $pet): JsonResponse
    {
        $request->user()->favoritePets()->detach($pet->id);

        return response()->json(['message' => 'Removed from favorites.']);
    }
}
