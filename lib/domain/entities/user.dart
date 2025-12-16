class User {
  final String uid;
  final String? email;
  final String? displayName;
  final String? photoURL;

  const User({
    required this.uid,
    this.email,
    this.displayName,
    this.photoURL,
  });
}
