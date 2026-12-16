class ChartPointModel {
  final String date;
  final String label;
  final int stressLevel;
  final bool hasComplaint;

  ChartPointModel({
    required this.date,
    required this.label,
    required this.stressLevel,
    required this.hasComplaint,
  });

  factory ChartPointModel.fromJson(Map<String, dynamic> json) {
    return ChartPointModel(
      date: (json['date'] ?? '').toString(),
      label: (json['label'] ?? '').toString(),
      stressLevel: (json['stress_level'] ?? 1) as int,
      hasComplaint: json['has_complaint'] == true,
    );
  }
}

class PatternModel {
  final int totalLogs;
  final bool showAlert;
  final String alertTitle;
  final String alertMessage;
  final List<ChartPointModel> chartPoints;
  final Map<int, int> stressCounts;
  final int highStressPct;
  final int otherDaysPct;
  final int completeMealPct;
  final int missedMealPct;
  final int completeDaysCount;
  final int mealComplaintDaysCount;
  final int missedComplaintDaysCount;
  final int missedSarapanPct;
  final int missedMakanSiangPct;
  final int missedMakanMalamPct;

  PatternModel({
    required this.totalLogs,
    required this.showAlert,
    required this.alertTitle,
    required this.alertMessage,
    required this.chartPoints,
    required this.stressCounts,
    required this.highStressPct,
    required this.otherDaysPct,
    required this.completeMealPct,
    required this.missedMealPct,
    required this.completeDaysCount,
    required this.mealComplaintDaysCount,
    required this.missedComplaintDaysCount,
    required this.missedSarapanPct,
    required this.missedMakanSiangPct,
    required this.missedMakanMalamPct,
  });

  factory PatternModel.fromJson(Map<String, dynamic> json) {
    final alert = json['alert'] as Map<String, dynamic>? ?? {};
    final rawCounts = json['stress_counts'] as Map<String, dynamic>? ?? {};
    final stressComp =
        json['stress_vs_complaint'] as Map<String, dynamic>? ?? {};
    final mealComp = json['meal_vs_complaint'] as Map<String, dynamic>? ?? {};
    final missed =
        json['missed_meals_on_complaint'] as Map<String, dynamic>? ?? {};

    return PatternModel(
      totalLogs: (json['total_logs'] ?? 0) as int,
      showAlert: alert['show'] == true,
      alertTitle: (alert['title'] ?? 'Pola yang perlu diperhatikan').toString(),
      alertMessage: (alert['message'] ?? '').toString(),
      chartPoints: (json['chart_points'] as List<dynamic>? ?? [])
          .map((e) => ChartPointModel.fromJson(e))
          .toList(),
      stressCounts: {
        1: (rawCounts['1'] ?? 0) as int,
        2: (rawCounts['2'] ?? 0) as int,
        3: (rawCounts['3'] ?? 0) as int,
        4: (rawCounts['4'] ?? 0) as int,
        5: (rawCounts['5'] ?? 0) as int,
      },
      highStressPct: (stressComp['high_stress_pct'] ?? 0) as int,
      otherDaysPct: (stressComp['other_days_pct'] ?? 0) as int,
      completeMealPct: (mealComp['complete_meal_pct'] ?? 0) as int,
      missedMealPct: (mealComp['missed_meal_pct'] ?? 0) as int,
      completeDaysCount: (mealComp['complete_days_count'] ?? 0) as int,
      mealComplaintDaysCount: (mealComp['complaint_days_count'] ?? 0) as int,
      missedComplaintDaysCount: (missed['complaint_days_count'] ?? 0) as int,
      missedSarapanPct: (missed['sarapan_pct'] ?? 0) as int,
      missedMakanSiangPct: (missed['makan_siang_pct'] ?? 0) as int,
      missedMakanMalamPct: (missed['makan_malam_pct'] ?? 0) as int,
    );
  }
}
