<?php

namespace App\Http\Controllers\Api\Admin;

use App\Enums\ApplicationStatus;
use App\Http\Controllers\Controller;
use App\Http\Requests\Admin\UpdateStatusRequest;
use App\Http\Resources\ApplicationResource;
use App\Models\AdoptionApplication;
use App\Services\ApplicationService;
use Illuminate\Http\Request;

/**
 * Keputusan adopsi ada di shelter/rescuer; admin mencatat status (blueprint 6.5).
 */
class ApplicationAdminController extends Controller
{
    public function __construct(private ApplicationService $service)
    {
    }

    public function index(Request $request)
    {
        $q = AdoptionApplication::with(['user:id,name,email,phone', 'pet.shelter', 'payment'])->latest('id');
        if ($status = $request->query('status')) {
            $q->where('status', $status);
        }

        return ApplicationResource::collection($q->paginate(30));
    }

    public function show(int $id): ApplicationResource
    {
        $app = AdoptionApplication::with(['user:id,name,email,phone', 'pet.shelter', 'payment.proofs', 'histories', 'pickup.clinic'])
            ->findOrFail($id);

        return new ApplicationResource($app);
    }

    public function updateStatus(UpdateStatusRequest $request, int $id): ApplicationResource
    {
        $app = AdoptionApplication::findOrFail($id);
        $app = $this->service->changeStatus(
            $app,
            ApplicationStatus::from($request->validated('status')),
            $request->user(),
            $request->validated('note'),
        );

        return new ApplicationResource($app->load(['pet.shelter', 'payment', 'histories']));
    }
}
