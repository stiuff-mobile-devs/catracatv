import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hive_ce_flutter/hive_ce_flutter.dart';

/// Único lugar que abre caixas do Hive, sempre cifradas. A chave é sorteada na
/// primeira abertura e guardada no armazenamento seguro do Android.
class HiveVault {
  static const _keyName = 'hive_encryption_key';

  // Com resetOnError, uma falha de leitura apagaria a chave e, com ela, o
  // acesso a tudo que já foi gravado.
  final _secureStorage = const FlutterSecureStorage(
    aOptions: AndroidOptions(resetOnError: false),
  );

  late final Future<HiveAesCipher> _cipher = _openCipher();

  /// Abre a caixa [name]. Com [disposable], uma caixa ilegível é apagada e
  /// recriada: use só para dados que podem ser perdidos, nunca para passagens.
  Future<Box<T>> openBox<T>(String name, {bool disposable = false}) async {
    final cipher = await _cipher;
    try {
      return await _open<T>(name, cipher, disposable);
    } catch (_) {
      if (!disposable) rethrow;
      await Hive.deleteBoxFromDisk(name);
      return _open<T>(name, cipher, disposable);
    }
  }

  // A recuperação automática do Hive descarta o que não consegue ler, então
  // só vale para caixas descartáveis.
  Future<Box<T>> _open<T>(String name, HiveAesCipher cipher, bool recover) =>
      Hive.openBox<T>(name, encryptionCipher: cipher, crashRecovery: recover);

  Future<HiveAesCipher> _openCipher() async {
    await Hive.initFlutter();
    final saved = await _secureStorage.read(key: _keyName);
    if (saved != null) return HiveAesCipher(base64Decode(saved));

    final key = Hive.generateSecureKey();
    await _secureStorage.write(key: _keyName, value: base64Encode(key));
    return HiveAesCipher(key);
  }
}
