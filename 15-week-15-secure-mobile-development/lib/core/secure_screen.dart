import 'dart:async';

import 'package:flutter/widgets.dart';

import 'screen_security.dart';

/// Membungkus layar yang memuat data sensitif dengan `FLAG_SECURE`.
///
/// Flag dipasang saat widget masuk ke pohon dan dilepas saat dibuang. Widget
/// ini tidak mengubah tampilan apa pun.
class SecureScreen extends StatefulWidget {
  const SecureScreen({super.key, required this.child});

  final Widget child;

  @override
  State<SecureScreen> createState() => _SecureScreenState();
}

class _SecureScreenState extends State<SecureScreen> {
  @override
  void initState() {
    super.initState();
    unawaited(ScreenSecurity.acquire());
  }

  @override
  void dispose() {
    unawaited(ScreenSecurity.release());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
