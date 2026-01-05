class HealthRecord {
  final int id;
  final int userId;
  final int? bloodPressureSystolic;
  final int? bloodPressureDiastolic;
  final double? bloodSugar;
  final double? weight;
  final double? height;
  final String? mood;
  final String? notes;
  final String? createdAt;
  final String? updatedAt;

  HealthRecord({
    required this.id,
    required this.userId,
    this.bloodPressureSystolic,
    this.bloodPressureDiastolic,
    this.bloodSugar,
    this.weight,
    this.height,
    this.mood,
    this.notes,
    this.createdAt,
    this.updatedAt,
  });

  factory HealthRecord.fromJson(Map<String, dynamic> json) {
    return HealthRecord(
      id: json['id'],
      userId: json['user_id'],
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
      notes: json['notes'],
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'blood_pressure_systolic': bloodPressureSystolic,
      'blood_pressure_diastolic': bloodPressureDiastolic,
      'blood_sugar': bloodSugar,
      'weight': weight,
      'height': height,
      'mood': mood,
      'notes': notes,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  Map<String, dynamic> toRequestJson() {
    return {
      'blood_pressure_systolic': bloodPressureSystolic,
      'blood_pressure_diastolic': bloodPressureDiastolic,
      'blood_sugar': bloodSugar,
      'weight': weight,
      'height': height,
      'mood': mood,
      'notes': notes,
    };
  }
}



