<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Concert;
use App\Models\JournalEntry;
use Illuminate\Http\Request;

class JournalController extends Controller
{
    // Get all journal entries belonging to the authenticated user.
    public function index(Request $request)
    {
        $entries = $request->user()
            ->journalEntries()
            ->with('concert')
            ->get()
            ->map(function ($entry) {
                return [
                    'concert_id' => $entry->concert->external_id,
                    'rating' => $entry->rating,
                    'favorite_track' => $entry->favorite_track,
                    'mood_tags' => $entry->mood_tags ?? [],
                    'companions' => $entry->companions,
                    'spot_in_venue' => $entry->spot_in_venue,
                    'memory_note' => $entry->memory_note,
                    'logged_at_label' => $entry->logged_at_label,
                    'highlight_quote' => $entry->highlight_quote,
                ];
            });

        return response()->json([
            'entries' => $entries,
        ]);
    }

    // Create or update a journal entry.
    public function store(Request $request, string $externalId)
    {
        $validated = $request->validate([
            'rating' => ['required', 'integer', 'min:0', 'max:5'],
            'favorite_track' => ['nullable', 'string'],
            'mood_tags' => ['nullable', 'array'],
            'mood_tags.*' => ['string'],
            'companions' => ['nullable', 'string'],
            'spot_in_venue' => ['nullable', 'string'],
            'memory_note' => ['nullable', 'string'],
            'logged_at_label' => ['nullable', 'string'],
            'highlight_quote' => ['nullable', 'string'],
        ]);

        $concert = Concert::where('external_id', $externalId)->firstOrFail();

        $entry = $request->user()->journalEntries()->updateOrCreate(
            ['concert_id' => $concert->id],
            [
                'rating' => $validated['rating'],
                'favorite_track' => $validated['favorite_track'] ?? '',
                'mood_tags' => $validated['mood_tags'] ?? [],
                'companions' => $validated['companions'] ?? '',
                'spot_in_venue' => $validated['spot_in_venue'] ?? '',
                'memory_note' => $validated['memory_note'] ?? '',
                'logged_at_label' => $validated['logged_at_label'] ?? '',
                'highlight_quote' => $validated['highlight_quote'] ?? '',
            ]
        );

        return response()->json([
            'message' => 'Journal saved successfully.',
            'entry' => $entry,
        ]);
    }

    // Delete a journal entry.
    public function destroy(Request $request, string $externalId)
    {
        $concert = Concert::where('external_id', $externalId)->firstOrFail();

        $request->user()
            ->journalEntries()
            ->where('concert_id', $concert->id)
            ->delete();

        return response()->json([
            'message' => 'Journal deleted successfully.',
            'external_id' => $externalId,
        ]);
    }
}
