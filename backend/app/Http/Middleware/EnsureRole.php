<?php

namespace App\Http\Middleware;

use Closure;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\Response;

/** Pembatas peran: ->middleware('role:admin'). Admin bekerja lewat sistem internal. */
class EnsureRole
{
    public function handle(Request $request, Closure $next, string $role): Response
    {
        if (! $request->user() || $request->user()->role !== $role) {
            return response()->json(['message' => 'You are not allowed to do this.'], 403);
        }

        return $next($request);
    }
}
