class AppUser {
  final String uid;
  final String email;
  final String displayName;

  const AppUser({
    required this.uid,
    required this.email,
    required this.displayName,
  });

  String get initials {
    final parts = displayName
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) {
      return email.isNotEmpty ? email[0].toUpperCase() : 'U';
    }
    if (parts.length == 1) {
      return parts.first.substring(0, parts.first.length >= 2 ? 2 : 1).toUpperCase();
    }
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  factory AppUser.fromMap(Map<String, dynamic> map, {required String uid}) {
    final rawName = (map['displayName'] as String?)?.trim() ?? '';
    final rawEmail = (map['email'] as String?)?.trim() ?? '';
    return AppUser(
      uid: uid,
      email: rawEmail,
      displayName: rawName.isNotEmpty ? rawName : 'EcoSearch User',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'email': email,
      'displayName': displayName,
    };
  }

  AppUser copyWith({
    String? email,
    String? displayName,
  }) {
    return AppUser(
      uid: uid,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
    );
  }
}
