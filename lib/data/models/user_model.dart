class UserModel {
  final String uid;
  final String role; // 'parent' | 'tutor'
  final String name;
  final String email;
  final String timezone;

  UserModel({
    required this.uid,
    required this.role,
    required this.name,
    required this.email,
    required this.timezone,
  });

  factory UserModel.fromMap(String id, Map<String, dynamic> map) {
    return UserModel(
      uid: id,
      role: map['role'] ?? 'parent',
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      timezone: map['timezone'] ?? 'UTC',
    );
  }

  Map<String, dynamic> toMap() => {
        'role': role,
        'name': name,
        'email': email,
        'timezone': timezone,
      };
}
