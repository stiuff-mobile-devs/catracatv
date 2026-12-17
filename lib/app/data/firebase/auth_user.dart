/// Pessoa autenticada no Firebase, sem tipos do pacote.
class AuthUser {
  const AuthUser({
    required this.uid,
    required this.email,
    required this.name,
    required this.emailVerified,
  });

  final String uid;
  final String email;
  final String name;
  final bool emailVerified;
}
