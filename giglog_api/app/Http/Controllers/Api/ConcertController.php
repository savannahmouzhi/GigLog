<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Concert;

class ConcertController extends Controller
{
    public function index()
    {
        $concerts = Concert::where('is_past', false)
            ->orderBy('year')
            ->orderBy('id')
            ->get();

        return response()->json([
            'concerts' => $concerts,
        ]);
    }
}
