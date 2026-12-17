/// Código que a pessoa digita no celular.
class DeviceCode {
  const DeviceCode({
    required this.deviceCode,
    required this.userCode,
    required this.verificationUrl,
    required this.expiresIn,
    required this.interval,
  });

  factory DeviceCode.fromJson(Map<String, dynamic> json) => DeviceCode(
    deviceCode: json['device_code'] as String,
    userCode: json['user_code'] as String,
    verificationUrl: json['verification_url'] as String,
    expiresIn: Duration(seconds: json['expires_in'] as int),
    interval: Duration(seconds: json['interval'] as int? ?? 5),
  );

  /// Segredo da tentativa: nunca mostrar nem registrar em log.
  final String deviceCode;
  final String userCode;
  final String verificationUrl;
  final Duration expiresIn;
  final Duration interval;
}

/// Resposta à pergunta "já aprovou?".
sealed class DevicePoll {
  const DevicePoll();
}

class DevicePending extends DevicePoll {
  const DevicePending({this.slowDown = false});

  /// O Google pediu para perguntar com menos frequência.
  final bool slowDown;
}

class DeviceApproved extends DevicePoll {
  const DeviceApproved(this.idToken);

  final String idToken;
}
