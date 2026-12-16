<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Concert;
use Illuminate\Http\Request;

class WishlistController extends Controller
{
    /**
     * Get the authenticated user's wishlist.
     */
    public function index(Request $request)
    {
        $concertIds = $request->user()
            ->wishlists()
            ->with('concert')
            ->get()
            ->pluck('concert.external_id')
            ->filter()
            ->values();

        return response()->json([
            'concert_ids' => $concertIds,
        ]);
    }

    /**
     * Add a concert to the authenticated user's wishlist.
     */
    public function store(Request $request, string $externalId)
    {
        $concert = Concert::where('external_id', $externalId)->firstOrFail();

        $request->user()->wishlists()->firstOrCreate([
            'concert_id' => $concert->id,
        ]);

        return response()->json([
            'message' => 'Concert added to wishlist.',
            'external_id' => $concert->external_id,
        ]);
    }

    /**
     * Remove a concert from the authenticated user's wishlist.
     */
    public function destroy(Request $request, string $externalId)
    {
        $concert = Concert::where('external_id', $externalId)->firstOrFail();

        $request->user()
            ->wishlists()
            ->where('concert_id', $concert->id)
            ->delete();

        return response()->json([
            'message' => 'Concert removed from wishlist.',
            'external_id' => $concert->external_id,
        ]);
    }
}
