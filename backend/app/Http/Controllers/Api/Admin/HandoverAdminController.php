<?php

namespace App\Http\Controllers\Api\Admin;

use App\Http\Controllers\Controller;
use App\Http\Resources\ApplicationResource;
use App\Models\AdoptionApplication;
use App\Services\ApplicationService;
use Illuminate\Http\Request;

/** Serah terima dikonfirmasi: Completed, hewan Adopted, sertifikat terbit. */
class HandoverAdminController extends Controller
{
    public function __construct(private ApplicationService $service)
    {
    }

    public function store(Request $request, int $id): ApplicationResource
    {
        $app = $this->service->complete(AdoptionApplication::findOrFail($id), $request->user());

        return new ApplicationResource($app->load(['pet.shelter', 'payment', 'histories']));
    }
}
