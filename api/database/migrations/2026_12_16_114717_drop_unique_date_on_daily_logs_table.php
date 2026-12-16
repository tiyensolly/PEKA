<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('daily_logs', function (Blueprint $table) {
            $table->index('user_id', 'daily_logs_user_id_index');
            $table->dropUnique('daily_logs_user_id_log_date_unique');
        });
    }

    public function down(): void
    {
        Schema::table('daily_logs', function (Blueprint $table) {
            $table->unique(['user_id', 'log_date'], 'daily_logs_user_id_log_date_unique');
            $table->dropIndex('daily_logs_user_id_index');
        });
    }
};