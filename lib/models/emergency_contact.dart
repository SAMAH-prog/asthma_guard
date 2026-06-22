
class EmergencyContact {
  final int? id;
  final String name;
  final String phoneNumber;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  EmergencyContact({
    this.id,
    required this.name,
    required this.phoneNumber,
    this.createdAt,
    this.updatedAt,
  });

  factory EmergencyContact.fromJson(Map<String, dynamic> json) {
    return EmergencyContact(
      id: json['id'],
      name: json['name'] ?? '',
      phoneNumber: json['phone_number'] ?? '',
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at']) : null,
      updatedAt: json['updated_at'] != null ? DateTime.parse(json['updated_at']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'phone_number': phoneNumber,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  EmergencyContact copyWith({
    int? id,
    String? name,
    String? phoneNumber,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return EmergencyContact(
      id: id ?? this.id,
      name: name ?? this.name,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  bool get isValid => name.isNotEmpty && _isValidPhone(phoneNumber);

  bool _isValidPhone(String phone) {
    final phoneRegExp = RegExp(r'^\+?[\d\s\-\(\)]{8,15}$');
    return phoneRegExp.hasMatch(phone.replaceAll(RegExp(r'\s+'), ''));
  }
}