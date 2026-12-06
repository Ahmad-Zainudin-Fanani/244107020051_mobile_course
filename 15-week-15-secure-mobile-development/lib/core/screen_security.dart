import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Fungsi yang menerapkan atau melepas proteksi layar di sisi platform.
typedef SecureFlagApplier = Future<void> Function(bool enabled);

/// Pengelola `FLAG_SECURE` berbasis referensi.
///
/// Beberapa layar sensitif dapat aktif bersamaan (mis. detail catatan dibuka
/// dari atas layar asisten). Flag hanya dilepas setelah layar terakhir yang
/// memintanya ditutup.
class ScreenSecurity {
  ScreenSecurity._();

  static const channelName = 'com.example.week5_offline_notes/security';
  static const _channel = MethodChannel(channelName);

  static int _holders = 0;
  static bool _enabled = false;
  static SecureFlagApplier _applier = _applyToPlatform;

  /// Menandai satu layar sensitif aktif dan memasang flag bila perlu.
  static Future<void> acquire() async {
    _holders++;
    if (_holders == 1) {
      await _setEnabled(true);
    }
  }

  /// Melepas satu layar sensitif dan menghapus flag bila tidak ada lagi.
  static Future<void> release() async {
    if (_holders == 0) return;
    _holders--;
    if (_holders == 0) {
      await _setEnabled(false);
    }
  }

  static Future<void> _setEnabled(bool enabled) async {
    if (_enabled == enabled) return;
    try {
      await _applier(enabled);
      _enabled = enabled;
    } catch (error) {
      // Platform lama atau test tanpa channel tidak boleh membuat UI gagal.
      if (kDebugMode) {
        debugPrint(
          '[ScreenSecurity] FLAG_SECURE tidak dapat diubah '
          '(${error.runtimeType}).',
        );
      }
    }
  }

  static Future<void> _applyToPlatform(bool enabled) {
    return _channel.invokeMethod<void>('setSecure', {'enabled': enabled});
  }

  @visibleForTesting
  static int get holders => _holders;

  @visibleForTesting
  static bool get isEnabled => _enabled;

  @visibleForTesting
  static void setApplierForTest(SecureFlagApplier? applier) {
    _applier = applier ?? _applyToPlatform;
  }

  @visibleForTesting
  static void resetForTest() {
    _holders = 0;
    _enabled = false;
    _applier = _applyToPlatform;
  }
}
