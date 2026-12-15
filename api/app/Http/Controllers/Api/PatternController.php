<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class PatternController extends Controller
{
    public function summary(Request $request): JsonResponse
    {
        $recentLogs = $request->user()->dailyLogs()
            ->orderByDesc('log_date')
            ->orderByDesc('id')
            ->limit(14)
            ->get()
            ->reverse()
            ->values();

        $total = $recentLogs->count();

        $chartPoints = [];
        $stressCounts = ['1' => 0, '2' => 0, '3' => 0, '4' => 0, '5' => 0];

        $highStressDays = 0;
        $highStressWithSymptom = 0;
        $otherStressDays = 0;
        $otherStressWithSymptom = 0;

        $completeMealDays = 0;
        $completeMealWithSymptom = 0;
        $missedMealDays = 0;
        $missedMealWithSymptom = 0;

        $symptomDaysCount = 0;
        $missedBreakfast = 0;
        $missedLunch = 0;
        $missedDinner = 0;

        $maxConsecutiveRisk = 0;
        $currentConsecutiveRisk = 0;

        foreach ($recentLogs as $log) {
            $symptoms = $log->symptoms ?? ['Tidak ada'];
            $hasSymptom = !empty($symptoms) && !in_array('Tidak ada', $symptoms, true);
            $stress = (int) $log->stress_level;

            $stressCounts[(string) $stress] = ($stressCounts[(string) $stress] ?? 0) + 1;

            $chartPoints[] = [
                'date' => $log->log_date->format('Y-m-d'),
                'label' => $log->log_date->locale('id')->translatedFormat('j M'),
                'stress_level' => $stress,
                'has_complaint' => $hasSymptom,
            ];

            if ($stress >= 4 && $hasSymptom) {
                $currentConsecutiveRisk++;
                $maxConsecutiveRisk = max($maxConsecutiveRisk, $currentConsecutiveRisk);
            } else {
                $currentConsecutiveRisk = 0;
            }

            if ($stress >= 4) {
                $highStressDays++;
                if ($hasSymptom) $highStressWithSymptom++;
            } else {
                $otherStressDays++;
                if ($hasSymptom) $otherStressWithSymptom++;
            }

            $isCompleteMeal = $log->ate_breakfast && $log->ate_lunch && $log->ate_dinner;
            if ($isCompleteMeal) {
                $completeMealDays++;
                if ($hasSymptom) $completeMealWithSymptom++;
            } else {
                $missedMealDays++;
                if ($hasSymptom) $missedMealWithSymptom++;
            }

            if ($hasSymptom) {
                $symptomDaysCount++;
                if (!$log->ate_breakfast) $missedBreakfast++;
                if (!$log->ate_lunch) $missedLunch++;
                if (!$log->ate_dinner) $missedDinner++;
            }
        }

        $pct = fn (int $num, int $den): int => $den > 0 ? (int) round(($num / $den) * 100) : 0;
        $showAlert = $maxConsecutiveRisk >= 3;

        return response()->json([
            'total_logs' => $total,
            'alert' => [
                'show' => $showAlert,
                'consecutive_days' => $maxConsecutiveRisk,
                'title' => 'Pola yang perlu diperhatikan',
                'message' => $showAlert
                    ? "{$maxConsecutiveRisk} hari berturut-turut stres tinggi disertai keluhan. Pertimbangkan bicara dengan tenaga kesehatan."
                    : '',
            ],
            'chart_points' => $chartPoints,
            'stress_counts' => $stressCounts,
            'stress_vs_complaint' => [
                'high_stress_pct' => $pct($highStressWithSymptom, $highStressDays),
                'other_days_pct' => $pct($otherStressWithSymptom, $otherStressDays),
            ],
            'meal_vs_complaint' => [
                'complete_meal_pct' => $pct($completeMealWithSymptom, $completeMealDays),
                'missed_meal_pct' => $pct($missedMealWithSymptom, $missedMealDays),
                'complete_days_count' => $completeMealDays,
                'complaint_days_count' => $symptomDaysCount,
            ],
            'missed_meals_on_complaint' => [
                'complaint_days_count' => $symptomDaysCount,
                'sarapan_pct' => $pct($missedBreakfast, $symptomDaysCount),
                'makan_siang_pct' => $pct($missedLunch, $symptomDaysCount),
                'makan_malam_pct' => $pct($missedDinner, $symptomDaysCount),
            ],
        ]);
    }
}