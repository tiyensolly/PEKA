<?php

use App\Http\Controllers\Api\AuthController;
use App\Http\Controllers\Api\DailyLogController;
use App\Http\Controllers\Api\PatternController;
use App\Http\Controllers\Api\ProfileController;
use Illuminate\Support\Facades\Route;
use Illuminate\Support\Facades\Storage;

Route::post('/register', [AuthController::class, 'register']);
Route::post('/login', [AuthController::class, 'login']);

Route::get('/files/{path}', function (string $path) {
    abort_unless(Storage::disk('public')->exists($path), 404);
    return response()->file(Storage::disk('public')->path($path), [
        'Access-Control-Allow-Origin' => '*',
    ]);
})->where('path', '.*');

Route::middleware('auth:sanctum')->group(function () {
    Route::post('/logout', [AuthController::class, 'logout']);

    Route::get('/profile', [ProfileController::class, 'show']);
    Route::put('/profile', [ProfileController::class, 'updateName']);

    Route::get('/logs', [DailyLogController::class, 'index']);
    Route::get('/logs/favorites', [DailyLogController::class, 'favorites']);
    Route::post('/logs', [DailyLogController::class, 'store']);
    Route::match(['post', 'put'], '/logs/{dailyLog}', [DailyLogController::class, 'update']);
    Route::patch('/logs/{dailyLog}/favorite', [DailyLogController::class, 'toggleFavorite']);
    Route::delete('/logs/{dailyLog}', [DailyLogController::class, 'destroy']);

    Route::get('/patterns', [PatternController::class, 'summary']);
});