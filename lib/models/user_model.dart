class UserModel {
  final String id;
  final String? fullName;
  final String email;
  final String? avatarUrl;
  final String loginProvider;
  final String role;
  final bool isGuest;
  final int? age;
  final bool profileCompleted;
  final DateTime createdAt;

  UserModel({
    required this.id,
    this.fullName,
    required this.email,
    this.avatarUrl,
    required this.loginProvider,
    this.role = 'Employee',
    this.isGuest = false,
    this.age,
    this.profileCompleted = false,
    required this.createdAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'],
      fullName: json['full_name'],
      email: json['email'],
      avatarUrl: json['avatar_url'],
      loginProvider: json['login_provider'] ?? 'email',
      role: json['role'] ?? 'Employee',
      isGuest: json['is_guest'] ?? false,
      age: json['age'],
      profileCompleted: json['profile_completed'] ?? false,
      createdAt: json['created_at'] != null 
          ? DateTime.parse(json['created_at']) 
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'full_name': fullName,
      'email': email,
      'avatar_url': avatarUrl,
      'login_provider': loginProvider,
      'role': role,
      'is_guest': isGuest,
      'age': age,
      'profile_completed': profileCompleted,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
