class EvidenceAttachment {
  const EvidenceAttachment({
    required this.id,
    required this.name,
    required this.type,
  });

  final String id;
  final String name;
  final String type;

  Map<String, dynamic> toJson() {
    return {'id': id, 'name': name, 'type': type};
  }

  factory EvidenceAttachment.fromJson(Map<String, dynamic> json) {
    return EvidenceAttachment(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? 'attachment',
      type: json['type']?.toString() ?? 'image',
    );
  }
}

class IncidentModel {
  const IncidentModel({
    required this.id,
    required this.category,
    required this.description,
    required this.attachments,
    required this.isAnonymous,
    required this.createdAt,
    this.latitude,
    this.longitude,
    this.status = 'draft',
  });

  final String id;
  final String category;
  final String description;
  final List<EvidenceAttachment> attachments;
  final bool isAnonymous;
  final DateTime createdAt;
  final double? latitude;
  final double? longitude;
  final String status;

  IncidentModel copyWith({
    String? id,
    String? category,
    String? description,
    List<EvidenceAttachment>? attachments,
    bool? isAnonymous,
    DateTime? createdAt,
    double? latitude,
    double? longitude,
    String? status,
  }) {
    return IncidentModel(
      id: id ?? this.id,
      category: category ?? this.category,
      description: description ?? this.description,
      attachments: attachments ?? this.attachments,
      isAnonymous: isAnonymous ?? this.isAnonymous,
      createdAt: createdAt ?? this.createdAt,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      status: status ?? this.status,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'category': category,
      'description': description,
      'attachments': attachments
          .map((attachment) => attachment.toJson())
          .toList(),
      'isAnonymous': isAnonymous,
      'createdAt': createdAt.toIso8601String(),
      'latitude': latitude,
      'longitude': longitude,
      'status': status,
    };
  }

  factory IncidentModel.fromJson(Map<String, dynamic> json) {
    final rawAttachments = json['attachments'];
    return IncidentModel(
      id: json['id']?.toString() ?? '',
      category: json['category']?.toString() ?? 'General',
      description: json['description']?.toString() ?? '',
      attachments: rawAttachments is List
          ? rawAttachments
                .whereType<Map>()
                .map(
                  (item) =>
                      EvidenceAttachment.fromJson(item.cast<String, dynamic>()),
                )
                .toList()
          : const <EvidenceAttachment>[],
      isAnonymous: json['isAnonymous'] == true,
      createdAt:
          DateTime.tryParse(json['createdAt']?.toString() ?? '') ??
          DateTime.now(),
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      status: json['status']?.toString() ?? 'submitted',
    );
  }
}
