class User {
  final String id;
  final String username;
  final String? email;
  final String? firstName;
  final String? lastName;
  final String token;
  final bool isLoggedIn;
  final DateTime createdAt;
  final DateTime updatedAt;

  const User({
    required this.id,
    required this.username,
    this.email,
    this.firstName,
    this.lastName,
    required this.token,
    required this.isLoggedIn,
    required this.createdAt,
    required this.updatedAt,
  });

  String get fullName => '$firstName $lastName'.trim();

  @override
  String toString() => 'User(id: $id, username: $username, email: $email)';
}