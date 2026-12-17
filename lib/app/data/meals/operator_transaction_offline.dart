import 'dart:convert';

/// Refeição guardada no aparelho. Os campos são os mesmos do UFF Mobile Plus.
class OperatorTransactionOffline {
  const OperatorTransactionOffline({
    required this.id,
    required this.entryTime,
    this.idCampus,
    this.campus,
    this.idOperator,
    this.idUser,
    this.processed = false,
    this.isSynced = false,
    this.isIduff = false,
  });

  /// Lê o que [toStorage] gravou. Lança erro se o registro estiver ilegível.
  factory OperatorTransactionOffline.fromStorage(String raw) {
    final json = jsonDecode(raw) as Map<String, dynamic>;
    return OperatorTransactionOffline(
      id: json['id'] as String,
      entryTime: DateTime.parse(json['entryTime'] as String),
      idCampus: json['idCampus'] as String?,
      campus: json['campus'] as String?,
      idOperator: json['idOperator'] as String?,
      idUser: json['idUser'] as String?,
      processed: json['processed'] as bool,
      isSynced: json['isSynced'] as bool,
      isIduff: json['isIduff'] as bool,
    );
  }

  /// UUID criado no aparelho. É também a chave no Hive.
  final String id;
  final DateTime entryTime;
  final String? idCampus;
  final String? campus;
  final String? idOperator;

  /// CPF quando [isIduff] é verdadeiro; senão, o valor do QR code.
  final String? idUser;
  final bool processed;

  /// `false` enquanto a refeição está pendente de registro no Firebase.
  final bool isSynced;
  final bool isIduff;

  String toStorage() => jsonEncode({
    'id': id,
    'entryTime': entryTime.toIso8601String(),
    'idCampus': idCampus,
    'campus': campus,
    'idOperator': idOperator,
    'idUser': idUser,
    'processed': processed,
    'isSynced': isSynced,
    'isIduff': isIduff,
  });
}
