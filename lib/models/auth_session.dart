import 'profile.dart';
import 'user.dart';

class AuthSession {
  const AuthSession({
    required this.user,
    required this.token,
    required this.profile,
  });

  final UserSummary user;
  final String token;
  final UserProfile profile;

  factory AuthSession.fromJson(Map<String, dynamic> json) {
    return AuthSession(
      user: UserSummary.fromJson(json['user'] as Map<String, dynamic>),
      token: json['token'] as String,
      profile: UserProfile.fromJson(json['profile'] as Map<String, dynamic>),
    );
  }
}
