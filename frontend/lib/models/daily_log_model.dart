import '../core/config/api_config.dart';

class DailyLogModel {
  final String uuid;
  final String logDate;
  final int stressLevel;
  final bool ateBreakfast;
  final bool ateLunch;
  final bool ateDinner;
  final List<String> symptoms;
  final int symptomSeverity; // 0=none, 1=Ringan, 2=Sedang, 3=Berat
  final List<String> triggers;
  final String? note;
  final String? photoUrl;
  final bool isFavorite;

  DailyLogModel({
    required this.uuid,
    required this.logDate,
    required this.stressLevel,
    required this.ateBreakfast,
    required this.ateLunch,
    required this.ateDinner,
    required this.symptoms,
    required this.symptomSeverity,
    required this.triggers,
    this.note,
    this.photoUrl,
    required this.isFavorite,
  });

  String? get severityLabel {
    switch (symptomSeverity) {
      case 1:
        return 'Ringan';
      case 2:
        return 'Sedang';
      case 3:
        return 'Berat';
      default:
        return null;
    }
  }

  factory DailyLogModel.fromJson(Map<String, dynamic> json) {
    return DailyLogModel(
      uuid: (json['uuid'] ?? '').toString(),
      logDate: (json['log_date'] ?? '').toString(),
      stressLevel: (json['stress_level'] ?? 3) as int,
      ateBreakfast: json['ate_breakfast'] == true || json['ate_breakfast'] == 1,
      ateLunch: json['ate_lunch'] == true || json['ate_lunch'] == 1,
      ateDinner: json['ate_dinner'] == true || json['ate_dinner'] == 1,
      symptoms: List<String>.from(json['symptoms'] ?? const ['Tidak ada']),
      symptomSeverity: (json['symptom_severity'] ?? 0) as int,
      triggers: List<String>.from(json['triggers'] ?? const []),
      note: json['note'],
      photoUrl: json['photo_url'] != null
          ? ApiConfig.resolvePhotoUrl(json['photo_url'].toString())
          : null,
      isFavorite: json['is_favorite'] == true || json['is_favorite'] == 1,
    );
  }
}
