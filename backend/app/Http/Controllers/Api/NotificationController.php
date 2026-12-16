<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Resources\NotificationResource;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class NotificationController extends Controller
{
    /** Filter ?category=application|document|follow_up, sesuai tab di Notification center. */
    public function index(Request $request)
    {
        $q = $request->user()->appNotifications()->with(['application', 'pet'])->latest('id');
        if ($cat = $request->query('category')) {
            $q->where('category', $cat);
        }

        return NotificationResource::collection($q->paginate(30));
    }

    /** Untuk titik merah di ikon lonceng. */
    public function unreadCount(Request $request): JsonResponse
    {
        return response()->json([
            'unread' => $request->user()->appNotifications()->whereNull('read_at')->count(),
        ]);
    }

    public function read(Request $request, int $id): JsonResponse
    {
        $request->user()->appNotifications()->whereKey($id)->firstOrFail()->update(['read_at' => now()]);

        return response()->json(['message' => 'Marked as read.']);
    }

    public function readAll(Request $request): JsonResponse
    {
        $q = $request->user()->appNotifications()->whereNull('read_at');
        if ($cat = $request->query('category')) {
            $q->where('category', $cat);
        }
        $q->update(['read_at' => now()]);

        return response()->json(['message' => 'All marked as read.']);
    }
}
