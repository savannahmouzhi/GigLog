
<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('journal_entries', function (Blueprint $table) {
            $table->id();

            $table->foreignId('user_id')
                ->constrained()
                ->cascadeOnDelete();

            $table->foreignId('concert_id')
                ->constrained()
                ->cascadeOnDelete();

            $table->unsignedTinyInteger('rating')->default(0);
            $table->string('favorite_track')->default('');
            $table->json('mood_tags')->nullable();
            $table->text('companions')->nullable();
            $table->string('spot_in_venue')->default('');
            $table->text('memory_note')->nullable();
            $table->string('logged_at_label')->default('');
            $table->text('highlight_quote')->nullable();

            $table->timestamps();

            $table->unique(['user_id', 'concert_id']);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('journal_entries');
    }
};
