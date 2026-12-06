import 'package:flutter_riverpod/flutter_riverpod.dart';

// Provider untuk force offline secara deterministik (simulasi offline)
class ForceOfflineNotifier extends Notifier<bool> {
  @override
  bool build() => false;
  void toggle(bool val) => state = val;
}

final forceOfflineProvider = NotifierProvider<ForceOfflineNotifier, bool>(
  ForceOfflineNotifier.new,
);
