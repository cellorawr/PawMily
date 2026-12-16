<?php

namespace App\Http\Controllers\Api\Admin;

use App\Enums\PaymentStatus;
use App\Http\Controllers\Controller;
use App\Http\Requests\Admin\PickupRequest;
use App\Models\AdoptionApplication;
use App\Services\NotificationService;
use Illuminate\Http\JsonResponse;

/** Klinik mitra ditentukan shelter/rescuer; adopter tidak memilih. */
class PickupAdminController extends Controller
{
    public function __construct(private NotificationService $notifications)
    {
    }

    public function store(PickupRequest $request, int $id): JsonResponse
    {
        $app = AdoptionApplication::with(['payment', 'pet'])->findOrFail($id);
        abort_unless($app->payment?->status === PaymentStatus::Paid, 422, 'Pickup can be set after payment is confirmed.');

        $pickup = $app->pickup()->updateOrCreate([], $request->validated());

        $this->notifications->notify(
            $app->user_id, 'application', 'Pickup details updated',
            "Pickup information for {$app->pet->name} is ready. Open it to see the clinic and schedule.",
            'pickup', $app->id, $app->pet_id,
        );

        return response()->json(['data' => $pickup->load('clinic')]);
    }
}
