<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Post;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Storage;

class PostController extends Controller
{
    public function index(Request $request)
    {
        $posts = Post::with(['user', 'concert'])
            ->latest()
            ->get()
            ->map(function ($post) use ($request) {
                return $this->formatPost($post, $request);
            });

        return response()->json([
            'message' => 'Feed retrieved successfully.',
            'data' => $posts,
        ]);
    }

    public function store(Request $request)
    {
        $validated = $request->validate([
            'caption' => ['required', 'string', 'max:2000'],
            'image' => ['required', 'image', 'mimes:jpg,jpeg,png,webp', 'max:10240'],
            'concert_id' => ['nullable', 'exists:concerts,id'],
        ]);

        $imagePath = $request->file('image')->store('posts', 'public');

        $post = $request->user()->posts()->create([
            'caption' => $validated['caption'],
            'image_path' => $imagePath,
            'concert_id' => $validated['concert_id'] ?? null,
        ]);

        $post->load(['user', 'concert']);

        return response()->json([
            'message' => 'Post created successfully.',
            'data' => $this->formatPost($post, $request),
        ], 201);
    }

    public function destroy(Request $request, Post $post)
    {
        // Only the owner can delete their post.
        abort_unless(
            $request->user()->id === $post->user_id,
            403,
            'You are not allowed to delete this post.'
        );

        $imagePath = $post->image_path;

        DB::transaction(function () use ($post) {
            // Remove likes associated with this post.
            $post->likes()->delete();

            // Delete the post itself.
            $post->delete();
        });

        // Remove the uploaded image from public storage.
        if ($imagePath) {
            Storage::disk('public')->delete($imagePath);
        }

        return response()->json([
            'message' => 'Post deleted successfully.',
        ]);
    }

    public function like(Request $request, Post $post)
    {
        $result = DB::transaction(function () use ($request, $post) {
            $lockedPost = Post::whereKey($post->id)
                ->lockForUpdate()
                ->firstOrFail();

            $existingLike = $lockedPost->likes()
                ->where('user_id', $request->user()->id)
                ->first();

            if (!$existingLike) {
                $lockedPost->likes()->create([
                    'user_id' => $request->user()->id,
                ]);

                $lockedPost->increment('likes_count');
            }

            return $lockedPost->fresh()->likes_count;
        });

        return response()->json([
            'message' => 'Post liked successfully.',
            'is_liked' => true,
            'likes_count' => $result,
        ]);
    }

    public function unlike(Request $request, Post $post)
    {
        $result = DB::transaction(function () use ($request, $post) {
            $lockedPost = Post::whereKey($post->id)
                ->lockForUpdate()
                ->firstOrFail();

            $existingLike = $lockedPost->likes()
                ->where('user_id', $request->user()->id)
                ->first();

            if ($existingLike) {
                $existingLike->delete();

                $lockedPost->decrement('likes_count');
            }

            return $lockedPost->fresh()->likes_count;
        });

        return response()->json([
            'message' => 'Post unliked successfully.',
            'is_liked' => false,
            'likes_count' => $result,
        ]);
    }

    private function formatPost(Post $post, Request $request): array
    {
        return [
            'id' => $post->id,
            'caption' => $post->caption,
            'image_url' => $post->image_path
                ? url('/media/' . $post->image_path)
                : null,
            'likes_count' => $post->likes_count,
            'is_liked' => $post->likes()
                ->where('user_id', $request->user()->id)
                ->exists(),
            'concert_id' => $post->concert_id,
            'created_at' => $post->created_at?->toISOString(),
            'user' => [
                'id' => $post->user->id,
                'name' => $post->user->name,
                'handle' => $post->user->handle,
                'avatar_url' => $post->user->avatar_url,
            ],
            'concert' => $post->concert ? [
                'id' => $post->concert->id,
                'artist' => $post->concert->artist,
                'venue' => $post->concert->venue,
            ] : null,
        ];
    }
}
