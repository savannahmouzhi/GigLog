<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\HasMany;

class Concert extends Model
{
    protected $fillable = [
        'external_id',
        'artist',
        'tour_name',
        'genre',
        'venue',
        'city',
        'date_label',
        'short_date',
        'year',
        'doors_time',
        'show_time',
        'description',
        'support_acts',
        'setlist',
        'ticket_status',
        'starting_price_usd',
        'ticket_tiers',
        'poster_style',
        'is_featured',
        'is_past',
        'days_until',
    ];

    protected function casts(): array
    {
        return [
            'support_acts' => 'array',
            'setlist' => 'array',
            'ticket_tiers' => 'array',
            'poster_style' => 'array',
            'is_featured' => 'boolean',
            'is_past' => 'boolean',
            'year' => 'integer',
            'starting_price_usd' => 'integer',
            'days_until' => 'integer',
        ];
    }

    public function wishlists(): HasMany
    {
        return $this->hasMany(Wishlist::class);
    }
}
