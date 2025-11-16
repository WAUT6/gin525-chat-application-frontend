class UserSummary {
  const UserSummary({required this.id, required this.username});

  final int id;
  final String username;

  factory UserSummary.fromJson(Map<String, dynamic> json) {
    return UserSummary(
      id: json['id'] as int,
      username: json['username'] as String,
    );
  }
}
