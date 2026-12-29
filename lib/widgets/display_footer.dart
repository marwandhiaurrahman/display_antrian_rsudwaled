import 'package:material_ui/material_ui.dart';

class DisplayFooter extends StatefulWidget {
  const DisplayFooter({super.key});

  @override
  State<DisplayFooter> createState() => _DisplayFooterState();
}

class _DisplayFooterState extends State<DisplayFooter>
    with SingleTickerProviderStateMixin {
  static const String _marqueeText =
      'Selamat Datang di Instalasi Farmasi Rawat Jalan RSUD Waled Kabupaten Cirebon  •  '
      'Harap periksa kembali identitas, jumlah obat, dan aturan pakai sebelum meninggalkan loket penyerahan obat  •  '
      'Semoga Lekas Sembuh.          ';

  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 26),
    )..repeat();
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
            return AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                final totalDistance = constraints.maxWidth + 1400;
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
                  style: TextStyle(
                    color: Color(0xFFECFDF5),
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.3,
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
