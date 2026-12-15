<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\DailyLog;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Storage;

class DailyLogController extends Controller
{
    public function index(Request $request): JsonResponse
    {
        $query = $request->user()->dailyLogs()
            ->orderByDesc('log_date')
            ->orderByDesc('id');

        if ($request->filled('month')) {
            $parts = explode('-', (string) $request->input('month'));
            if (count($parts) === 2) {
                $query->whereYear('log_date', (int) $parts[0])
                      ->whereMonth('log_date', (int) $parts[1]);
            }
        }

        return response()->json([
            'logs' => $query->get(),
        ]);
    }

    public function store(Request $request): JsonResponse
    {
        $data = $this->validatePayload($request);
        $logDate = $data['log_date'] ?? now()->toDateString();

        $exists = $request->user()->dailyLogs()
            ->whereDate('log_date', $logDate)
            ->exists();

        if ($exists) {
            return response()->json([
                'message' => 'Catatan untuk tanggal ini sudah ada. Silakan ubah dari Beranda atau pilih tanggal lain.',
            ], 422);
        }

        $photoPath = null;
        if ($request->hasFile('photo')) {
            $photoPath = $request->file('photo')->store('daily_logs', 'public');
        }

        $log = $request->user()->dailyLogs()->create([
            'log_date' => $logDate,
            'stress_level' => $data['stress_level'],
            'ate_breakfast' => $data['ate_breakfast'],
            'ate_lunch' => $data['ate_lunch'],
            'ate_dinner' => $data['ate_dinner'],
            'symptoms' => $data['symptoms'],
            'symptom_severity' => $data['symptom_severity'],
            'triggers' => $data['triggers'],
            'note' => $data['note'],
            'photo_path' => $photoPath,
            'is_favorite' => false,
        ]);

        return response()->json([
            'message' => 'Catatan berhasil disimpan.',
            'log' => $log,
        ], 201);
    }

    public function favorites(Request $request): JsonResponse
    {
        $logs = $request->user()->dailyLogs()
            ->where('is_favorite', true)
            ->orderByDesc('log_date')
            ->orderByDesc('id')
            ->get();

        return response()->json([
            'logs' => $logs,
        ]);
    }

    public function update(Request $request, DailyLog $dailyLog): JsonResponse
    {
        abort_if($dailyLog->user_id !== $request->user()->id, 403, 'Akses ditolak.');

        $data = $this->validatePayload($request);
        $photoPath = $dailyLog->photo_path;

        if ($request->boolean('remove_photo') && $photoPath) {
            Storage::disk('public')->delete($photoPath);
            $photoPath = null;
        }

        if ($request->hasFile('photo')) {
            if ($photoPath) {
                Storage::disk('public')->delete($photoPath);
            }
            $photoPath = $request->file('photo')->store('daily_logs', 'public');
        }

        $dailyLog->update([
            'log_date' => $data['log_date'] ?? $dailyLog->log_date->format('Y-m-d'),
            'stress_level' => $data['stress_level'],
            'ate_breakfast' => $data['ate_breakfast'],
            'ate_lunch' => $data['ate_lunch'],
            'ate_dinner' => $data['ate_dinner'],
            'symptoms' => $data['symptoms'],
            'symptom_severity' => $data['symptom_severity'],
            'triggers' => $data['triggers'],
            'note' => $data['note'],
            'photo_path' => $photoPath,
        ]);

        return response()->json([
            'message' => 'Catatan berhasil diperbarui.',
            'log' => $dailyLog->fresh(),
        ]);
    }

    public function toggleFavorite(Request $request, DailyLog $dailyLog): JsonResponse
    {
        abort_if($dailyLog->user_id !== $request->user()->id, 403, 'Akses ditolak.');

        $dailyLog->update([
            'is_favorite' => !$dailyLog->is_favorite,
        ]);

        return response()->json([
            'message' => $dailyLog->is_favorite
                ? 'Ditambahkan ke catatan favorit.'
                : 'Dihapus dari catatan favorit.',
            'log' => $dailyLog->fresh(),
        ]);
    }

    public function destroy(Request $request, DailyLog $dailyLog): JsonResponse
    {
        abort_if($dailyLog->user_id !== $request->user()->id, 403, 'Akses ditolak.');

        if ($dailyLog->photo_path) {
            Storage::disk('public')->delete($dailyLog->photo_path);
        }

        $dailyLog->delete();

        return response()->json([
            'message' => 'Catatan berhasil dihapus.',
        ]);
    }

    private function validatePayload(Request $request): array
    {
        $request->validate([
            'log_date' => ['nullable', 'date'],
            'stress_level' => ['required', 'integer', 'between:1,5'],
            'symptom_severity' => ['nullable', 'integer', 'between:0,3'],
            'note' => ['nullable', 'string', 'max:2000'],
            'photo' => ['nullable', 'image', 'max:5120'],
        ]);

        $symptoms = $this->parseJsonArray($request->input('symptoms'));
        if (empty($symptoms)) {
            $symptoms = ['Tidak ada'];
        }
        $hasSymptom = !in_array('Tidak ada', $symptoms, true);

        return [
            'log_date' => $request->input('log_date'),
            'stress_level' => (int) $request->input('stress_level'),
            'ate_breakfast' => filter_var($request->input('ate_breakfast', false), FILTER_VALIDATE_BOOLEAN),
            'ate_lunch' => filter_var($request->input('ate_lunch', false), FILTER_VALIDATE_BOOLEAN),
            'ate_dinner' => filter_var($request->input('ate_dinner', false), FILTER_VALIDATE_BOOLEAN),
            'symptoms' => $symptoms,
            'symptom_severity' => $hasSymptom ? max(1, (int) $request->input('symptom_severity', 2)) : 0,
            'triggers' => $this->parseJsonArray($request->input('triggers')),
            'note' => $request->input('note'),
        ];
    }

    private function parseJsonArray(mixed $value): array
    {
        if (is_array($value)) {
            return array_values($value);
        }
        if (is_string($value) && $value !== '') {
            $decoded = json_decode($value, true);
            return is_array($decoded) ? array_values($decoded) : [];
        }
        return [];
    }
}