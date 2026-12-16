
<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('concerts', function (Blueprint $table) {
            $table->id();

            $table->string('artist');
            $table->string('tour_name');
            $table->string('genre');
            $table->string('venue');
            $table->string('city');

            $table->string('date_label');
            $table->string('short_date');
            $table->unsignedSmallInteger('year');

            $table->string('doors_time')->nullable();
            $table->string('show_time')->nullable();
            $table->text('description')->nullable();

            $table->json('support_acts')->nullable();
            $table->json('setlist')->nullable();

            $table->string('ticket_status')->default('onSale');
            $table->unsignedInteger('starting_price_usd')->default(0);
            $table->json('ticket_tiers')->nullable();

            $table->json('poster_style')->nullable();

            $table->boolean('is_featured')->default(false);
            $table->boolean('is_past')->default(false);
            $table->unsignedInteger('days_until')->nullable();

            $table->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('concerts');
    }
};
