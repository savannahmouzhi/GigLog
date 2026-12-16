<?php

use Illuminate\Support\Facades\Route;
use App\Http\Controllers\Api\AuthController;
use App\Http\Controllers\Api\ConcertController;
use App\Http\Controllers\Api\PostController;
use App\Http\Controllers\Api\WishlistController;
use App\Http\Controllers\Api\ArchiveController;
use App\Http\Controllers\Api\JournalController;

Route::post('/register', [AuthController::class, 'register']);
Route::post('/login', [AuthController::class, 'login']);

// Public Concerts
Route::get('/concerts', [ConcertController::class, 'index']);

Route::middleware('auth:sanctum')->group(function () {
    Route::post('/logout', [AuthController::class, 'logout']);
    Route::get('/user', [AuthController::class, 'profile']);

    // Edit Profile
    Route::put('/profile', [AuthController::class, 'updateProfile']);

    // Posts
    Route::get('/posts', [PostController::class, 'index']);
    Route::post('/posts', [PostController::class, 'store']);
    Route::delete('/posts/{post}', [PostController::class, 'destroy']);

    // Likes
    Route::post('/posts/{post}/like', [PostController::class, 'like']);
    Route::delete('/posts/{post}/like', [PostController::class, 'unlike']);

    // Wishlist
    Route::get('/wishlist', [WishlistController::class, 'index']);
    Route::post('/wishlist/{externalId}', [WishlistController::class, 'store']);
    Route::delete('/wishlist/{externalId}', [WishlistController::class, 'destroy']);

    // Archive
    Route::get('/archive', [ArchiveController::class, 'index']);
    Route::post('/archive/{externalId}', [ArchiveController::class, 'store']);
    Route::delete('/archive/{externalId}', [ArchiveController::class, 'destroy']);

    // Journal
    Route::get('/journal', [JournalController::class, 'index']);
    Route::post('/journal/{externalId}', [JournalController::class, 'store']);
    Route::delete('/journal/{externalId}', [JournalController::class, 'destroy']);
});
