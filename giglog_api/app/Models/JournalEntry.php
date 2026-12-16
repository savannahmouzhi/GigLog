<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class JournalEntry extends Model
{
    protected $fillable = [
        'user_id',
        'concert_id',
        'rating',
        'favorite_track',
        'mood_tags',
        'companions',
        'spot_in_venue',
        'memory_note',
        'logged_at_label',
        'highlight_quote',
    ];

    protected function casts(): array
    {
        return [
            'rating' => 'integer',
            'mood_tags' => 'array',
        ];
    }

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }

    public function concert(): BelongsTo
    {
        return $this->belongsTo(Concert::class);
    }
}
