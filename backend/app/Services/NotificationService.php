<?php

namespace App\Services;

use App\Models\AppNotification;
use App\Models\User;

/**
 * Membuat notifikasi dalam aplikasi. Gunakan istilah yang tidak ambigu
 * (blueprint 4.15): "Application sent", bukan "Application received".
 */
class NotificationService
{
    public function notify(
        User|int $user,
        string $category,
        string $title,
        string $body,
        string $target = 'none',
        ?int $applicationId = null,
        ?int $petId = null,
        ?int $day = null,
    ): AppNotification {
        return AppNotification::create([
            'user_id' => $user instanceof User ? $user->id : $user,
            'category' => $category,
            'title' => $title,
            'body' => $body,
            'target' => $target,
            'adoption_application_id' => $applicationId,
            'pet_id' => $petId,
            'day' => $day,
        ]);
    }
}
