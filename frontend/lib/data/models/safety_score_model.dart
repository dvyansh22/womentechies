class SafetyScoreModel {
  const SafetyScoreModel({
    required this.zoneName,
    required this.score,
    required this.riskLevel,
    required this.tips,
    required this.updatedAt,
  });

  final String zoneName;
  final double score;
  final String riskLevel;
  final List<String> tips;
  final DateTime updatedAt;

  SafetyScoreModel copyWith({
    String? zoneName,
    double? score,
    String? riskLevel,
    List<String>? tips,
    DateTime? updatedAt,
  }) {
    return SafetyScoreModel(
      zoneName: zoneName ?? this.zoneName,
      score: score ?? this.score,
      riskLevel: riskLevel ?? this.riskLevel,
      tips: tips ?? this.tips,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'zoneName': zoneName,
      'score': score,
      'riskLevel': riskLevel,
      'tips': tips,
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory SafetyScoreModel.fromJson(Map<String, dynamic> json) {
    return SafetyScoreModel(
      zoneName:
          json['zoneName']?.toString() ??
          json['zone']?.toString() ??
          'Bengaluru Central',
      score: (json['score'] as num?)?.toDouble() ?? 82,
      riskLevel: json['riskLevel']?.toString() ?? 'Moderate',
      tips:
          (json['tips'] as List<dynamic>?)
              ?.map((item) => item.toString())
              .toList() ??
          const [
            'Prefer well-lit main roads after 8 PM.',
            'Keep live tracking enabled on solo rides.',
            'Reach out to trusted contacts before switching routes.',
          ],
      updatedAt:
          DateTime.tryParse(json['updatedAt']?.toString() ?? '') ??
          DateTime.now(),
    );
  }
}
