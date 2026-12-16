<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Api\Concerns\FindsOwnApplication;
use App\Http\Controllers\Controller;
use App\Http\Requests\FollowUpRequest;
use App\Http\Resources\FollowupReportResource;
use App\Models\FollowupReport;
use App\Services\NotificationService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Storage;

/**
 * Follow-up pasca-adopsi (blueprint 4.18). Jadwal hari ke-7/30/90 adalah rancangan
 * monitoring PawMily, bukan standar medis. Form bisa diisi kapan saja setelah Completed.
 */
class FollowUpController extends Controller
{
    use FindsOwnApplication;

    public function __construct(private NotificationService $notifications)
    {
    }

    public function index(Request $request, int $id): JsonResponse
    {
        $app = $this->ownApplication($request, $id, ['followUps']);
        abort_unless($app->completed_at !== null, 403, 'Follow-up opens after the adoption is completed.');

        $sent = $app->followUps->keyBy('day');
        $schedule = collect(config('pawmily.follow_up_days'))->map(fn (int $day) => [
            'day' => $day,
            'due_on' => $app->completed_at->copy()->addDays($day)->toDateString(),
            'status' => $sent->has($day) ? 'sent' : ($app->completed_at->copy()->addDays($day)->isPast() ? 'due' : 'upcoming'),
        ]);

        return response()->json(['data' => [
            'schedule' => $schedule,
            'reports' => FollowupReportResource::collection($app->followUps->sortBy('day')->values()),
            'next_day' => $schedule->firstWhere('status', '!=', 'sent')['day'] ?? null,
            'disclaimer' => 'This schedule is a PawMily monitoring plan, not a medical standard. '
                .'Reports do not replace a veterinary check-up.',
        ]]);
    }

    public function store(FollowUpRequest $request, int $id): JsonResponse
    {
        $app = $this->ownApplication($request, $id, ['pet.shelter']);
        abort_unless($app->completed_at !== null, 403, 'Follow-up opens after the adoption is completed.');

        $data = $request->validated();
        $existing = $app->followUps()->where('day', $data['day'])->first();

        $payload = [
            'condition' => $data['condition'],
            'signs' => $data['signs'] ?? [],
            'notes' => $data['notes'] ?? null,
            'submitted_at' => now(),
        ];
        if ($request->hasFile('photo')) {
            if ($existing?->photo_path) {
                Storage::disk('local')->delete($existing->photo_path);
            }
            $payload['photo_path'] = $request->file('photo')->store("followups/{$app->id}", 'local');
        }

        $report = $app->followUps()->updateOrCreate(['day' => $data['day']], $payload);

        $pet = $app->pet;
        $this->notifications->notify(
            $app->user_id, 'follow_up', "Day-{$data['day']} report sent",
            "Thank you! {$pet->shelter->name} received your update about {$pet->name}.",
            'none', $app->id, $pet->id,
        );

        $nextDay = collect(config('pawmily.follow_up_days'))
            ->first(fn (int $d) => ! $app->followUps()->where('day', $d)->exists());
        if ($nextDay && $request->user()->preference('followup_reminders', true)) {
            $this->notifications->notify(
                $app->user_id, 'follow_up', "Reminder: Day-{$nextDay} report",
                "Your next check-in for {$pet->name} is around ".$app->completed_at->copy()->addDays($nextDay)->format('j M Y').'.',
                'follow_up', $app->id, $pet->id, $nextDay,
            );
        }

        return response()->json([
            'data' => new FollowupReportResource($report),
            'next_day' => $nextDay,
        ], $existing ? 200 : 201);
    }

    public function photo(Request $request, int $id, FollowupReport $report)
    {
        $app = $this->ownApplication($request, $id);
        abort_unless($report->adoption_application_id === $app->id, 404);
        abort_unless($report->photo_path && Storage::disk('local')->exists($report->photo_path), 404, 'File not found.');

        return Storage::disk('local')->response($report->photo_path);
    }
}
