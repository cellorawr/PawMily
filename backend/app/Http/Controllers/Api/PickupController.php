<?php

namespace App\Http\Controllers\Api;

use App\Enums\PaymentStatus;
use App\Http\Controllers\Api\Concerns\FindsOwnApplication;
use App\Http\Controllers\Controller;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class PickupController extends Controller
{
    use FindsOwnApplication;

    /** Informasi klinik tampil setelah pembayaran Paid (blueprint 4.13). */
    public function show(Request $request, int $id): JsonResponse
    {
        $app = $this->ownApplication($request, $id, ['pet.clinic', 'pickup.clinic', 'payment']);

        $paid = $app->payment?->status === PaymentStatus::Paid || $app->completed_at !== null;
        abort_unless($paid, 403, 'Pickup information is available after your payment is confirmed.');

        // Klinik ditentukan shelter/rescuer, bukan dipilih adopter.
        $clinic = $app->pickup?->clinic ?? $app->pet->clinic;

        return response()->json(['data' => [
            'clinic' => $clinic ? [
                'name' => $clinic->name,
                'address' => $clinic->address,
                'phone' => $clinic->phone,
                'hours' => $clinic->hours,
            ] : null,
            'scheduled_at' => $app->pickup?->scheduled_at?->toIso8601String(),
            'notes' => $app->pickup?->notes,
            'schedule_note' => 'The pickup schedule is coordinated with the shelter/rescuer and the partner clinic.',
            'pickup_code' => $app->pickup_code,
            'handover_status' => $app->completed_at ? 'completed' : 'waiting',
            'preparation' => [
                'Show your adoption code and a valid ID.',
                'Bring a carrier (cats) or a leash and collar (dogs).',
                'Prepare a quiet, safe space at home for the first days.',
            ],
        ]]);
    }
}
