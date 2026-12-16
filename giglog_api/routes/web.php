<?php

use Illuminate\Support\Facades\Route;

Route::get('/', function () {
    return view('welcome');
});

Route::get('/media/posts/{filename}', function (string $filename) {
    abort_unless(
        preg_match('/^[A-Za-z0-9._-]+$/', $filename),
        404
    );

    $path = storage_path('app/public/posts/' . $filename);

    abort_unless(is_file($path), 404);

    return response()->file($path, [
        'Content-Type' => mime_content_type($path),
        'Access-Control-Allow-Origin' => '*',
        'Access-Control-Allow-Methods' => 'GET, OPTIONS',
        'Access-Control-Allow-Headers' => '*',
    ]);
})->where('filename', '[A-Za-z0-9._-]+');