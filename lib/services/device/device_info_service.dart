import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:equatable/equatable.dart';
import 'package:package_info_plus/package_info_plus.dart';

class DeviceInfo extends Equatable {
  const DeviceInfo({
    required this.manufacturer,
    required this.model,
    required this.os,
    required this.osVersion,
    required this.appVersion,
  });

  final String manufacturer;
  final String model;
  final String os;
  final String osVersion;
  final String appVersion;

  /// Single-line, human-readable form stored with each feedback entry.
  String get summary =>
      '$manufacturer $model · $os $osVersion · App v$appVersion';

  @override
  List<Object?> get props => [manufacturer, model, os, osVersion, appVersion];
}

class DeviceInfoService {
  DeviceInfoService({DeviceInfoPlugin? plugin})
      : _plugin = plugin ?? DeviceInfoPlugin();

  final DeviceInfoPlugin _plugin;

  Future<DeviceInfo> collect() async {
    var manufacturer = 'Unknown';
    var model = 'Unknown';
    var os = Platform.operatingSystem;
    var osVersion = '';
    var appVersion = 'unknown';

    try {
      final pkg = await PackageInfo.fromPlatform();
      appVersion = '${pkg.version}+${pkg.buildNumber}';
    } catch (_) {}

    try {
      if (Platform.isAndroid) {
        final i = await _plugin.androidInfo;
        manufacturer = _cap(i.manufacturer);
        model = i.model;
        os = 'Android';
        osVersion = '${i.version.release} (SDK ${i.version.sdkInt})';
      } else if (Platform.isIOS) {
        final i = await _plugin.iosInfo;
        manufacturer = 'Apple';
        model = i.utsname.machine;
        os = i.systemName;
        osVersion = i.systemVersion;
      } else if (Platform.isWindows) {
        final i = await _plugin.windowsInfo;
        manufacturer = 'PC';
        model = i.computerName;
        os = 'Windows';
        osVersion = i.productName;
      } else if (Platform.isMacOS) {
        final i = await _plugin.macOsInfo;
        manufacturer = 'Apple';
        model = i.model;
        os = 'macOS';
        osVersion = i.osRelease;
      } else if (Platform.isLinux) {
        final i = await _plugin.linuxInfo;
        manufacturer = 'PC';
        model = i.prettyName;
        os = 'Linux';
        osVersion = i.versionId ?? '';
      }
    } catch (_) {
      // Fall through with whatever we have; never block a submission on this.
    }

    return DeviceInfo(
      manufacturer: manufacturer,
      model: model,
      os: os,
      osVersion: osVersion.isEmpty ? 'n/a' : osVersion,
      appVersion: appVersion,
    );
  }

  static String _cap(String s) =>
      s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
}
