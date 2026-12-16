
<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('users', function (Blueprint $table) {
            $table->string('handle')->unique()->after('name');
            $table->string('city')->nullable();
            $table->text('bio')->nullable();
            $table->string('avatar_url')->nullable();
            $table->json('favorite_genres')->nullable();
        });
    }

    public function down(): void
    {
        Schema::table('users', function (Blueprint $table) {
            $table->dropUnique(['handle']);
            $table->dropColumn([
                'handle',
                'city',
                'bio',
                'avatar_url',
                'favorite_genres',
            ]);
        });
    }
};
