class UserProfile {
  final String id;
  final String name;
  final String email;
  final String? phone;
  final String? birthDate;
  final String role;
  final String? address;
  final String? village;
  final String? district;
  final String? city;
  final String? province;
  final String? postalCode;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;

  const UserProfile({
    required this.id,
    required this.name,
    required this.email,
    this.phone,
    this.birthDate,
    required this.role,
    this.address,
    this.village,
    this.district,
    this.city,
    this.province,
    this.postalCode,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: json['id'] as String,
      name: json['name'] as String,
      email: json['email'] as String,
      phone: json['phone'] as String?,
      birthDate: json['birth_date'] as String?,
      role: json['role'] as String,
      address: json['address'] as String?,
      village: json['village'] as String?,
      district: json['district'] as String?,
      city: json['city'] as String?,
      province: json['province'] as String?,
      postalCode: json['postal_code'] as String?,
      isActive: json['is_active'] as bool,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'email': email,
      'phone': phone,
      'birth_date': birthDate,
      'address': address,
      'village': village,
      'district': district,
      'city': city,
      'province': province,
      'postal_code': postalCode,
    };
  }

  UserProfile copyWith({
    String? name,
    String? email,
    String? phone,
    String? birthDate,
    String? address,
    String? village,
    String? district,
    String? city,
    String? province,
    String? postalCode,
  }) {
    return UserProfile(
      id: id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      birthDate: birthDate ?? this.birthDate,
      role: role,
      address: address ?? this.address,
      village: village ?? this.village,
      district: district ?? this.district,
      city: city ?? this.city,
      province: province ?? this.province,
      postalCode: postalCode ?? this.postalCode,
      isActive: isActive,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UserProfile && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'UserProfile(id: $id, name: $name, email: $email, role: $role)';
  }
}

class ProfileResponse {
  final bool success;
  final String message;
  final UserProfile? data;

  const ProfileResponse({
    required this.success,
    required this.message,
    this.data,
  });

  factory ProfileResponse.fromJson(Map<String, dynamic> json) {
    return ProfileResponse(
      success: json['success'] as bool,
      message: json['message'] as String,
      data: json['data'] != null
          ? UserProfile.fromJson(json['data'] as Map<String, dynamic>)
          : null,
    );
  }
}
