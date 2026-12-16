<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Concert;
use Illuminate\Http\Request;

class ArchiveController extends Controller
{
    public function index(Request $request)
    {
        $concertIds = $request->user()
            ->attendedConcerts()
            ->with('concert')
            ->get()
            ->pluck('concert.external_id')
            ->filter()
            ->values();

        return response()->json([
            'concert_ids' => $concertIds,
        ]);
    }

    public function store(Request $request, string $externalId)
    {
        $concert = Concert::where('external_id', $externalId)->firstOrFail();

        $request->user()->attendedConcerts()->firstOrCreate([
            'concert_id' => $concert->id,
        ]);

        return response()->json([
            'message' => 'Concert added to archive.',
            'external_id' => $concert->external_id,
        ]);
    }

    public function destroy(Request $request, string $externalId)
    {
        $concert = Concert::where('external_id', $externalId)->firstOrFail();

        $request->user()
            ->attendedConcerts()
            ->where('concert_id', $concert->id)
            ->delete();

        return response()->json([
            'message' => 'Concert removed from archive.',
            'external_id' => $concert->external_id,
        ]);
    }
}
