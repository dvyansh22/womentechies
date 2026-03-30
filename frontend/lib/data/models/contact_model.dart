class ContactModel {
  const ContactModel({
    required this.id,
    required this.name,
    required this.phone,
    required this.relationship,
    this.isPrimary = false,
  });

  final String id;
  final String name;
  final String phone;
  final String relationship;
  final bool isPrimary;

  ContactModel copyWith({
    String? id,
    String? name,
    String? phone,
    String? relationship,
    bool? isPrimary,
  }) {
    return ContactModel(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      relationship: relationship ?? this.relationship,
      isPrimary: isPrimary ?? this.isPrimary,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'contact_name': name,
      'contact_phone': phone,
      'relationship': relationship,
      'isPrimary': isPrimary,
    };
  }

  factory ContactModel.fromJson(Map<String, dynamic> json) {
    return ContactModel(
      id: json['id']?.toString() ?? '',
      name:
          json['name']?.toString() ??
          json['contact_name']?.toString() ??
          '',
      phone:
          json['phone']?.toString() ??
          json['contact_phone']?.toString() ??
          '',
      relationship: json['relationship']?.toString() ?? 'Trusted contact',
      isPrimary: json['isPrimary'] == true,
    );
  }
}
