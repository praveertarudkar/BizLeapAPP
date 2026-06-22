import 'package:local_auth/local_auth.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final biometricServiceProvider = Provider((ref) => BiometricService());

class BiometricService {
  final LocalAuthentication _auth = LocalAuthentication();
  final FlutterSecureStorage _storage = const FlutterSecureStorage();
  
  static const String _biometricEnabledKey = 'isBiometricEnabled';

  Future<bool> isBiometricAvailable() async {
    if (kIsWeb) return false;
    try {
      final bool canAuthenticateWithBiometrics = await _auth.canCheckBiometrics;
      final bool canAuthenticate = canAuthenticateWithBiometrics || await _auth.isDeviceSupported();
      return canAuthenticate;
    } on PlatformException catch (_) {
      return false;
    }
  }

  Future<bool> authenticate() async {
    if (kIsWeb) return true; // Skip on web
    try {
      return await _auth.authenticate(
        localizedReason: 'Please authenticate to access your BizLeap workspace',
        persistAcrossBackgrounding: true,
        biometricOnly: false,
      );
    } on PlatformException catch (_) {
      return false;
    }
  }

  Future<void> enableBiometric(bool enable) async {
    await _storage.write(key: _biometricEnabledKey, value: enable.toString());
  }

  Future<bool> isBiometricEnabled() async {
    final value = await _storage.read(key: _biometricEnabledKey);
    return value == 'true';
  }
}
