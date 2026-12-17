import 'package:catracatv/app/config/env_config.dart';

class OperatorGroup {
  const OperatorGroup({this.gid, this.email});

  factory OperatorGroup.fromJson(Map<String, dynamic> json) => OperatorGroup(
    gid: json['gid']?.toString() ?? json['id']?.toString(),
    email: json['email']?.toString(),
  );

  final String? gid;
  final String? email;
}

/// Grupo dos controladores de acesso do RU.
const accessControllersGid = '50022';

/// Quem pode operar a catraca. É a mesma regra do UFF Mobile Plus: o gid dos
/// controladores de acesso ou o grupo Google deles.
bool isCatracaOperator(
  Iterable<OperatorGroup> groups, {
  String operatorsGroupEmail = Secrets.catracaOperatorsGroupEmail,
}) {
  final groupEmail = operatorsGroupEmail.toLowerCase();
  return groups.any(
    (group) =>
        group.gid == accessControllersGid ||
        (groupEmail.isNotEmpty && group.email?.toLowerCase() == groupEmail),
  );
}
