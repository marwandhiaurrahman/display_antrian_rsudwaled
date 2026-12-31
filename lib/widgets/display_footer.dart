import 'package:material_ui/material_ui.dart';

class DisplayFooter extends StatefulWidget {
  const DisplayFooter({super.key});

  @override
  State<DisplayFooter> createState() => _DisplayFooterState();
}

class _DisplayFooterState extends State<DisplayFooter>
    with SingleTickerProviderStateMixin {
  static const String _marqueeText =
      'Selamat datang di Instalasi Farmasi Rawat Jalan RSUD Waled Kabupaten Cirebon  •  '
      'Terima kasih atas kesabaran Bapak/Ibu dalam menunggu panggilan antrian  •  '
      'Mohon perhatikan layar monitor dan panggilan suara, serta siapkan nomor antrian dan identitas pasien saat menuju loket  •  '
      'Sebelum meninggalkan loket, silakan periksa kembali nama pasien, jenis, jumlah obat, dan aturan pakai bersama petugas kami  •  '
      'Apabila ada pertanyaan seputar penggunaan obat, jangan ragu untuk berkonsultasi dengan apoteker kami  •  '
      'Semoga sehat selalu dan lekas sembuh. Terima kasih atas kepercayaan Anda.';

  static const TextStyle _marqueeStyle = TextStyle(
    color: Color(0xFFECFDF5),
    fontSize: 14,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.3,
  );

  static const double _scrollSpeedPxPerSecond = 80;

  late final AnimationController _controller;
  late final double _textWidth;
  Duration? _lastDuration;

  @override
  void initState() {
    super.initState();
    final painter = TextPainter(
      text: const TextSpan(text: _marqueeText, style: _marqueeStyle),
      maxLines: 1,
      textDirection: TextDirection.ltr,
    )..layout();
    _textWidth = painter.width;
    painter.dispose();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 40),
    )..repeat();
  }

  void _syncDuration(double totalDistance) {
    final seconds = (totalDistance / _scrollSpeedPxPerSecond).clamp(20.0, 120.0);
    final targetDuration = Duration(milliseconds: (seconds * 1000).round());
    if (_lastDuration != targetDuration) {
      _lastDuration = targetDuration;
      _controller
        ..duration = targetDuration
        ..repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 7),
      decoration: const BoxDecoration(
        color: Color(0xFF042F2E),
        border: Border(
          top: BorderSide(color: Color(0xFF10B981), width: 2),
        ),
      ),
      child: ClipRect(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final totalDistance = constraints.maxWidth + _textWidth + 60;
            _syncDuration(totalDistance);
            return AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                final dx = constraints.maxWidth -
                    (_controller.value * totalDistance);
                return Transform.translate(
                  offset: Offset(dx, 0),
                  child: child,
                );
              },
              child: const SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                physics: NeverScrollableScrollPhysics(),
                child: Text(
                  _marqueeText,
                  maxLines: 1,
                  softWrap: false,
                  style: _marqueeStyle,
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
