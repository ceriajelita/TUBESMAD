class AdviceResponse {
  final String message;
  final AdviceData? data;
  final List<HealthAdvice>? advice;

  AdviceResponse({
    required this.message,
    this.data,
    this.advice,
  });

  factory AdviceResponse.fromJson(Map<String, dynamic> json) {
    return AdviceResponse(
      message: json['message'] ?? '',
      data: json['data'] != null ? AdviceData.fromJson(json['data']) : null,
      advice: json['advice'] != null
          ? (json['advice'] as List)
              .map((item) => HealthAdvice.fromJson(item))
              .toList()
          : null,
    );
  }
}

class AdviceData {
  final LatestRecord? latestRecord;
  final List<HealthAdvice> advice;

  AdviceData({
    this.latestRecord,
    required this.advice,
  });

  factory AdviceData.fromJson(Map<String, dynamic> json) {
    return AdviceData(
      latestRecord: json['latest_record'] != null
          ? LatestRecord.fromJson(json['latest_record'])
          : null,
      advice: json['advice'] != null
          ? (json['advice'] as List)
              .map((item) => HealthAdvice.fromJson(item))
              .toList()
          : [],
    );
  }
}

class LatestRecord {
  final int id;
  final String? createdAt;
  final int? bloodPressureSystolic;
  final int? bloodPressureDiastolic;
  final double? bloodSugar;
  final double? weight;
  final double? height;
  final String? mood;

  LatestRecord({
    required this.id,
    this.createdAt,
    this.bloodPressureSystolic,
    this.bloodPressureDiastolic,
    this.bloodSugar,
    this.weight,
    this.height,
    this.mood,
  });

  factory LatestRecord.fromJson(Map<String, dynamic> json) {
    return LatestRecord(
      id: json['id'],
      createdAt: json['created_at'],
      bloodPressureSystolic: json['blood_pressure_systolic'],
      bloodPressureDiastolic: json['blood_pressure_diastolic'],
      bloodSugar: json['blood_sugar'] != null
          ? double.tryParse(json['blood_sugar'].toString())
          : null,
      weight: json['weight'] != null
          ? double.tryParse(json['weight'].toString())
          : null,
      height: json['height'] != null
          ? double.tryParse(json['height'].toString())
          : null,
      mood: json['mood'],
    );
  }
}

class HealthAdvice {
  final String type;
  final String level;
  final String message;
  final List<String> recommendations;

  HealthAdvice({
    required this.type,
    required this.level,
    required this.message,
    required this.recommendations,
  });

  factory HealthAdvice.fromJson(Map<String, dynamic> json) {
    return HealthAdvice(
      type: json['type'] ?? '',
      level: json['level'] ?? '',
      message: json['message'] ?? '',
      recommendations: json['recommendations'] != null
          ? List<String>.from(json['recommendations'])
          : [],
    );
  }
}



