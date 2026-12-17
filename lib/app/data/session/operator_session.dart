/// Operador que entrou nesta TV. Não guarda token: a sessão é do Firebase.
class OperatorSession {
  const OperatorSession({
    required this.uid,
    required this.name,
    required this.email,
    required this.lastVerifiedAt,
  });

  factory OperatorSession.fromJson(Map<String, dynamic> json) =>
      OperatorSession(
        uid: json['uid'] as String,
        name: json['name'] as String,
        email: json['email'] as String,
        lastVerifiedAt: DateTime.parse(json['lastVerifiedAt'] as String),
      );

  final String uid;
  final String name;
  final String email;

  /// Última vez em que o servidor confirmou que a pessoa é operadora.
  final DateTime lastVerifiedAt;

  OperatorSession verifiedAt(DateTime date) =>
      OperatorSession(uid: uid, name: name, email: email, lastVerifiedAt: date);

  Map<String, dynamic> toJson() => {
    'uid': uid,
    'name': name,
    'email': email,
    'lastVerifiedAt': lastVerifiedAt.toUtc().toIso8601String(),
  };
}
