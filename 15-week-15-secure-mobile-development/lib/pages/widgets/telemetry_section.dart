import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../core/telemetry.dart';

/// Kartu persetujuan dan status monitoring.
///
/// Telemetri bersifat opt-in. Selama [consent] bernilai `false`, Firebase tidak
/// diinisialisasi dan tombol event tidak mengirim apa pun. Data yang dikirim
/// hanya peristiwa teknis yang sudah ditetapkan di [Telemetry]; tidak ada judul
/// catatan, isi catatan, maupun identitas pengguna.
class TelemetrySection extends StatefulWidget {
  const TelemetrySection({
    super.key,
    required this.consent,
    required this.onConsentChanged,
  });

  /// Pilihan pengguna saat ini.
  final bool consent;

  /// Dipanggil saat pengguna mengubah sakelar izin.
  final ValueChanged<bool> onConsentChanged;

  @override
  State<TelemetrySection> createState() => _TelemetrySectionState();
}

class _TelemetrySectionState extends State<TelemetrySection> {
  bool _busy = false;
  String? _lastAction;

  bool get _allowed => widget.consent;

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
        SwitchListTile(
          key: const Key('telemetry-consent-switch'),
          secondary: Icon(
            _allowed ? Icons.shield_outlined : Icons.shield_moon_outlined,
            color: _allowed
                ? theme.colorScheme.primary
                : theme.colorScheme.onSurfaceVariant,
          ),
          title: const Text(
            'Izinkan telemetri',
            style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
          ),
          subtitle: Text(
            _allowed
                ? 'Aktif atas izin Anda. Hanya data teknis, tanpa isi catatan.'
                : 'Nonaktif. Tidak ada data yang dikirim ke Firebase.',
          ),
          value: _allowed,
          onChanged: _busy ? null : widget.onConsentChanged,
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Event teknis non-sensitif: beta_feedback_sent dan '
                'note_created. Laporan error memuat jenis error, bukan isi '
                'catatan atau API key.',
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
                    onPressed: (_busy || !_allowed) ? null : _sendBetaEvent,
                    icon: const Icon(Icons.insights_outlined, size: 18),
                    label: const Text('Catat event beta'),
                  ),
                  if (kDebugMode)
                    OutlinedButton.icon(
                      key: const Key('telemetry-test-error'),
                      onPressed: (_busy || !_allowed) ? null : _sendTestError,
                      icon: const Icon(Icons.bug_report_outlined, size: 18),
                      label: const Text('Uji error'),
                    ),
                ],
              ),
              if (!_allowed) ...[
                const SizedBox(height: 10),
                Text(
                  'Aktifkan izin telemetri untuk mengirim event.',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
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
