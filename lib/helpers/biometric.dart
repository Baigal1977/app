import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:local_auth/local_auth.dart';

/// Biometric (Face ID / fingerprint) "quick login" for a saved account.
///
/// The API issues short-lived tokens with no refresh (see the session-expiry
/// handling in AppModel), so a stored token would be useless within a couple of
/// hours. Instead we keep the account CREDENTIALS in the platform secure store
/// (iOS Keychain / Android Keystore-backed EncryptedSharedPreferences) and
/// re-login with them after a successful biometric check.
class BiometricAuth {
  BiometricAuth._();

  static final LocalAuthentication _auth = LocalAuthentication();
  static const FlutterSecureStorage _store = FlutterSecureStorage();

  static const _kEnabled = 'bio_enabled';
  static const _kId = 'bio_identifier';
  static const _kPw = 'bio_password';

  /// The device has biometric hardware AND the user has enrolled at least one
  /// face/fingerprint. False on anything unsupported (old OS, no enrollment) or
  /// any platform error.
  static Future<bool> isDeviceSupported() async {
    try {
      if (!await _auth.isDeviceSupported()) return false;
      if (!await _auth.canCheckBiometrics) return false;
      final types = await _auth.getAvailableBiometrics();
      return types.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  /// True when the user turned biometric login on and credentials are stored.
  static Future<bool> isEnabled() async {
    try {
      return (await _store.read(key: _kEnabled)) == '1';
    } catch (_) {
      return false;
    }
  }

  /// Store credentials and mark biometric login on.
  static Future<void> enable(String identifier, String password) async {
    await _store.write(key: _kId, value: identifier);
    await _store.write(key: _kPw, value: password);
    await _store.write(key: _kEnabled, value: '1');
  }

  /// Turn biometric login off and wipe the stored credentials.
  static Future<void> disable() async {
    try {
      await _store.delete(key: _kId);
      await _store.delete(key: _kPw);
      await _store.delete(key: _kEnabled);
    } catch (_) {
      // best-effort
    }
  }

  /// Show the OS biometric sheet. Returns true only on a successful match.
  static Future<bool> authenticate({
    String reason = 'Нэвтрэхийн тулд баталгаажуулна уу',
  }) async {
    try {
      return await _auth.authenticate(
        localizedReason: reason,
        options: const AuthenticationOptions(
          biometricOnly: true,
          stickyAuth: true,
        ),
      );
    } catch (_) {
      return false;
    }
  }

  /// The stored (identifier, password), or null if none saved.
  static Future<({String id, String pw})?> credentials() async {
    try {
      final id = await _store.read(key: _kId);
      final pw = await _store.read(key: _kPw);
      if (id == null || pw == null) return null;
      return (id: id, pw: pw);
    } catch (_) {
      return null;
    }
  }
}
