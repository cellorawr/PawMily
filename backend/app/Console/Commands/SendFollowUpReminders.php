<?php

namespace App\Console\Commands;

use App\Models\AdoptionApplication;
use App\Models\AppNotification;
use App\Services\NotificationService;
use Illuminate\Console\Command;

class SendFollowUpReminders extends Command
{
    protected $signature = 'followups:remind';
    protected $description = 'Remind adopters of day 7/30/90 follow-up reports';

    public function handle(NotificationService $notifications): int
    {
        $sent = 0;
        $apps = AdoptionApplication::with(['user', 'pet', 'followUps'])->whereNotNull('completed_at')->get();

        foreach ($apps as $app) {
            if (! $app->user->preference('followup_reminders', true)) {
                continue;
            }
            foreach (config('pawmily.follow_up_days') as $day) {
                if (now()->lt($app->completed_at->copy()->addDays($day))) {
                    continue;
                }
                if ($app->followUps->contains('day', $day)) {
                    continue;
                }
                // Hindari duplikat.
                $dup = AppNotification::where('user_id', $app->user_id)
                    ->where('adoption_application_id', $app->id)
                    ->where('category', 'follow_up')
                    ->where('day', $day)
                    ->where('title', "Day-{$day} report is due")
                    ->exists();
                if ($dup) {
                    continue;
                }
                $notifications->notify(
                    $app->user, 'follow_up', "Day-{$day} report is due",
                    "How is {$app->pet->name} doing? Share a quick update.",
                    'follow_up', $app->id, $app->pet_id, $day,
                );
                $sent++;
            }
        }
        $this->info("Sent {$sent} reminder(s).");

        return self::SUCCESS;
    }
}
