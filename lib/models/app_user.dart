class AppUser {
  final String uid;
  final String email;
  final String role; // 'manager' or 'user'
  final String? displayName;

  AppUser({
    required this.uid,
    required this.email,
    required this.role,
    this.displayName,
  });

  bool get isManager => role == 'manager';
  bool get isUser => role == 'user';

  factory AppUser.fromMap(String uid, Map<String, dynamic> data) {
    return AppUser(
      uid: uid,
      email: data['email'] ?? '',
      role: data['role'] ?? 'user',
      displayName: data['displayName'],
    );
  }
}