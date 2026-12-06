import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../core/telemetry.dart';

/// Kartu status monitoring untuk build beta.
///
/// Tombol event dan error non-fatal hanya mengirim data teknis yang sudah
/// ditetapkan di [Telemetry]; tidak ada judul catatan atau identitas pengguna.
class TelemetrySection extends StatefulWidget {
  const TelemetrySection({super.key});

  @override
  State<TelemetrySection> createState() => _TelemetrySectionState();
}

class _TelemetrySectionState extends State<TelemetrySection> {
  bool _busy = false;
  String? _lastAction;

  Future<void> _sendBetaEvent() async {
    setState(() {
      _busy = true;
      _lastAction = null;
    });

    final sent = await Telemetry.logBetaFeedback();
    if (!mounted) return;

    setState(() {
      _busy = false;
      _lastAction = sent
          ? 'Event beta_feedback_sent diproses SDK.'
          : 'Event belum terkirim. ${Telemetry.status}.';
    });
  }

  Future<void> _sendTestError() async {
    setState(() {
      _busy = true;
      _lastAction = null;
    });

    final sent = await Telemetry.recordTestError();
    if (!mounted) return;

    setState(() {
      _busy = false;
      _lastAction = sent
          ? 'Error non-fatal uji terkirim.'
          : 'Error uji belum terkirim. ${Telemetry.status}.';
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final active = Telemetry.isActive;

    return Column(
      children: [
        ListTile(
          leading: Icon(
            Icons.monitor_heart_outlined,
            color: theme.colorScheme.primary,
          ),
          title: const Text(
            'Beta & Monitoring',
            style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
          ),
          subtitle: Text(Telemetry.status),
          trailing: Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
            decoration: BoxDecoration(
              color: active
                  ? theme.colorScheme.primary.withValues(alpha: 0.12)
                  : theme.colorScheme.error.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              active ? 'AKTIF' : 'NONAKTIF',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.5,
                color: active
                    ? theme.colorScheme.primary
                    : theme.colorScheme.error,
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Event teknis non-sensitif: beta_feedback_sent dan '
                'note_created. Event beta_feedback_sent terverifikasi diterima '
                'di dashboard Realtime; laporan Crashlytics belum diverifikasi.',
                style: TextStyle(
                  fontSize: 12,
                  height: 1.4,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  FilledButton.tonalIcon(
                    key: const Key('telemetry-beta-event'),
                    onPressed: _busy ? null : _sendBetaEvent,
                    icon: const Icon(Icons.insights_outlined, size: 18),
                    label: const Text('Catat event beta'),
                  ),
                  if (kDebugMode)
                    OutlinedButton.icon(
                      key: const Key('telemetry-test-error'),
                      onPressed: _busy ? null : _sendTestError,
                      icon: const Icon(Icons.bug_report_outlined, size: 18),
                      label: const Text('Uji error'),
                    ),
                ],
              ),
              if (_lastAction != null) ...[
                const SizedBox(height: 10),
                Text(
                  _lastAction!,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: theme.colorScheme.primary,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
