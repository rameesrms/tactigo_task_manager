class UserProfile {
  final String uid;
  final String username;
  final String email;

  UserProfile({
    required this.uid,
    required this.username,
    required this.email,
  });

  factory UserProfile.fromMap(String id, Map<String, dynamic> data) {
    return UserProfile(
      uid: id,
      username: data['username'] ?? '',
      email: data['email'] ?? '',
    );
  }
}
