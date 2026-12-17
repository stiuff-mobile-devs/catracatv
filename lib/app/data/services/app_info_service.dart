import 'package:get/get.dart';
import 'package:package_info_plus/package_info_plus.dart';

/// Informações do próprio app.
class AppInfoService extends GetxService {
  Future<String> getVersion() async =>
      (await PackageInfo.fromPlatform()).version;
}
