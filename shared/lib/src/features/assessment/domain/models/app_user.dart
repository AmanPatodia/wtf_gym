import '../enums/app_enums.dart';

class AppUser {
  const AppUser({
    required this.id,
    required this.name,
    required this.role,
    required this.avatar,
    this.goal = '',
  });

  factory AppUser.fromJson(Map<String, Object?> json) => AppUser(
    id: json['id'] as String,
    name: json['name'] as String,
    role: UserRole.values.byName(json['role'] as String),
    avatar: json['avatar'] as String,
    goal: json['goal'] as String? ?? '',
  );

  final String id;
  final String name;
  final UserRole role;
  final String avatar;
  final String goal;

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'role': role.name,
    'avatar': avatar,
    'goal': goal,
  };
}
