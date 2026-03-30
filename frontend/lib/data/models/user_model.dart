class UserModel {
  const UserModel({
    required this.id,
    required this.fullName,
    required this.email,
    required this.phone,
    this.isDemoUser = false,
  });

  final String id;
  final String fullName;
  final String email;
  final String phone;
  final bool isDemoUser;

  String get initials {
    final parts = fullName
        .split(' ')
        .where((part) => part.trim().isNotEmpty)
        .toList();
    if (parts.isEmpty) {
      return 'SU';
    }
    if (parts.length == 1) {
      final first = parts.first;
      return first.length >= 2
          ? first.substring(0, 2).toUpperCase()
          : first.toUpperCase();
    }
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  UserModel copyWith({
    String? id,
    String? fullName,
    String? email,
    String? phone,
    bool? isDemoUser,
  }) {
    return UserModel(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      isDemoUser: isDemoUser ?? this.isDemoUser,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': fullName,
      'fullName': fullName,
      'email': email,
      'phone': phone,
      'isDemoUser': isDemoUser,
    };
  }

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id']?.toString() ?? '',
      fullName:
          json['fullName']?.toString() ??
          json['name']?.toString() ??
          'Suraksha User',
      email: json['email']?.toString() ?? '',
      phone: json['phone']?.toString() ?? '',
      isDemoUser: json['isDemoUser'] == true,
    );
  }
}
