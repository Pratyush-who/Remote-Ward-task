import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';

enum AuthResult { success, cancelled, unavailable, failed }

class BiometricService {
  BiometricService({LocalAuthentication? auth})
      : _auth = auth ?? LocalAuthentication();

  final LocalAuthentication _auth;

  /// Prompts for fingerprint/face, falling back to device PIN/pattern/password
  /// where the platform supports it.
  Future<AuthResult> authenticate({required String reason}) async {
    try {
      final supported = await _auth.isDeviceSupported();
      final canCheck = await _auth.canCheckBiometrics;
      if (!supported && !canCheck) return AuthResult.unavailable;

      final ok = await _auth.authenticate(
        localizedReason: reason,
        biometricOnly: false,
        persistAcrossBackgrounding: true,
      );
      return ok ? AuthResult.success : AuthResult.cancelled;
    } on LocalAuthException catch (e) {
      switch (e.code) {
        case LocalAuthExceptionCode.userCanceled:
        case LocalAuthExceptionCode.systemCanceled:
        case LocalAuthExceptionCode.timeout:
          return AuthResult.cancelled;
        case LocalAuthExceptionCode.noBiometricHardware:
        case LocalAuthExceptionCode.noBiometricsEnrolled:
        case LocalAuthExceptionCode.noCredentialsSet:
        case LocalAuthExceptionCode.biometricHardwareTemporarilyUnavailable:
          return AuthResult.unavailable;
        default:
          return AuthResult.failed;
      }
    } on PlatformException {
      return AuthResult.failed;
    }
  }
}
