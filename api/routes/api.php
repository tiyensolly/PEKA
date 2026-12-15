<?php

use App\Http\Controllers\Api\AuthController;
use App\Http\Controllers\Api\DailyLogController;
use App\Http\Controllers\Api\PatternController;
use App\Http\Controllers\Api\ProfileController;
use Illuminate\Support\Facades\Route;

Route::post('/register', [AuthController::class, 'register']);
Route::post('/login', [AuthController::class, 'login']);

Route::middleware('auth:sanctum')->group(function () {
    Route::post('/logout', [AuthController::class, 'logout']);

    Route::get('/profile', [ProfileController::class, 'show']);
    Route::put('/profile', [ProfileController::class, 'updateName']);

    Route::get('/logs', [DailyLogController::class, 'index']);
    Route::get('/logs/favorites', [DailyLogController::class, 'favorites']);
    Route::post('/logs', [DailyLogController::class, 'store']);
    Route::post('/logs/{dailyLog}', [DailyLogController::class, 'update']);
    Route::patch('/logs/{dailyLog}/favorite', [DailyLogController::class, 'toggleFavorite']);
    Route::delete('/logs/{dailyLog}', [DailyLogController::class, 'destroy']);

    Route::get('/patterns', [PatternController::class, 'summary']);
});