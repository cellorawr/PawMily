<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Api\Concerns\FindsOwnApplication;
use App\Http\Controllers\Controller;
use App\Http\Requests\StoreApplicationRequest;
use App\Http\Resources\ApplicationResource;
use App\Models\Pet;
use App\Services\ApplicationService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class ApplicationController extends Controller
{
    use FindsOwnApplication;

    public function __construct(private ApplicationService $service)
    {
    }

    public function index(Request $request)
    {
        $apps = $request->user()->applications()
            ->with(['pet.shelter', 'payment'])
            ->latest('id')
            ->get();

        return ApplicationResource::collection($apps);
    }

    public function store(StoreApplicationRequest $request): JsonResponse
    {
        $data = $request->validated();
        $answers = $data['answers'];
        $answers['commitments'] = array_map(fn ($v) => (bool) $v, $data['commitments']);

        $app = $this->service->submit(
            $request->user(),
            Pet::with('shelter')->findOrFail($data['pet_id']),
            ['answers' => $answers, 'contact_method' => $data['contact_method']],
        );

        return (new ApplicationResource($app->load(['pet.shelter', 'payment', 'histories'])))
            ->response()->setStatusCode(201);
    }

    public function show(Request $request, int $id): ApplicationResource
    {
        return new ApplicationResource(
            $this->ownApplication($request, $id, ['pet.shelter', 'payment.proofs', 'histories'])
        );
    }

    /** Batal oleh adopter (hanya sebelum Approved). */
    public function cancel(Request $request, int $id): ApplicationResource
    {
        $app = $this->service->cancelByUser($this->ownApplication($request, $id), $request->user());

        return new ApplicationResource($app->load(['pet.shelter', 'payment', 'histories']));
    }
}
