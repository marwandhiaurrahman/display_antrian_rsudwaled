import 'dart:async';
import 'package:material_ui/material_ui.dart';

class DisplayHeader extends StatefulWidget {
  const DisplayHeader({
    super.key,
    required this.depoLabel,
    required this.isCalling,
    required this.isConnected,
    required this.audioEnabled,
    required this.onToggleAudio,
    required this.onOpenSettings,
    this.onToggleFullscreen,
  });

  final String depoLabel;
  final bool isCalling;
  final bool isConnected;
  final bool audioEnabled;
  final VoidCallback onToggleAudio;
  final VoidCallback onOpenSettings;
  final VoidCallback? onToggleFullscreen;

  @override
  State<DisplayHeader> createState() => _DisplayHeaderState();
}

class _DisplayHeaderState extends State<DisplayHeader>
    with SingleTickerProviderStateMixin {
  late Timer _clockTimer;
  late DateTime _nowWib;
  late AnimationController _pulseController;

  static const _hari = [
    'Senin',
    'Selasa',
    'Rabu',
    'Kamis',
    'Jumat',
    'Sabtu',
    'Minggu',
  ];

  static const _bulan = [
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];

  @override
  void initState() {
    super.initState();
    _nowWib = _currentWib();
    _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) {
        setState(() {
          _nowWib = _currentWib();
        });
      }
    });
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..repeat(reverse: true);
  }

  DateTime _currentWib() {
    return DateTime.now().toUtc().add(const Duration(hours: 7));
  }

  @override
  void dispose() {
    _clockTimer.cancel();
    _pulseController.dispose();
    super.dispose();
  }

  String _twoDigits(int n) => n.toString().padLeft(2, '0');

  String get _timeText =>
      '${_twoDigits(_nowWib.hour)}:${_twoDigits(_nowWib.minute)}:${_twoDigits(_nowWib.second)} WIB';

  String get _dateText {
    final dayName = _hari[_nowWib.weekday - 1];
    final monthName = _bulan[_nowWib.month - 1];
    return '$dayName, ${_nowWib.day} $monthName ${_nowWib.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF065F46), Color(0xFF047857)],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Image.asset(
            'assets/images/logo_rsudwaled.png',
            height: 54,
            width: 54,
            fit: BoxFit.contain,
            errorBuilder: (_, _, _) => const Icon(
              Icons.local_hospital,
              color: Colors.white,
              size: 44,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'RSUD WALED KABUPATEN CIREBON',
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 21,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.6,
                    height: 1.15,
                  ),
                ),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    const Text(
                      'Antrian Farmasi Rawat Jalan',
                      style: TextStyle(
                        color: Color(0xFFECFDF5),
                        fontSize: 13.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const Text(
                      '•',
                      style: TextStyle(color: Color(0xFFA7F3D0)),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2.5,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFBBF24),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        widget.depoLabel,
                        style: const TextStyle(
                          color: Color(0xFF020617),
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: widget.isConnected
                            ? const Color(0xFF064E3B)
                            : const Color(0xFF7F1D1D),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: widget.isConnected
                              ? const Color(0xFF34D399)
                              : const Color(0xFFF87171),
                          width: 0.8,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 7,
                            height: 7,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: widget.isConnected
                                  ? const Color(0xFF34D399)
                                  : const Color(0xFFF87171),
                            ),
                          ),
                          const SizedBox(width: 5),
                          Text(
                            widget.isConnected ? 'Online' : 'Offline',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (widget.isCalling)
                      FadeTransition(
                        opacity: Tween<double>(begin: 0.55, end: 1.0)
                            .animate(_pulseController),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2.5,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF43F5E),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Text(
                            'Memanggil Antrian...',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextButton.icon(
                onPressed: widget.onToggleAudio,
                style: TextButton.styleFrom(
                  backgroundColor: const Color(0x99064E3B),
                  foregroundColor: const Color(0xFFECFDF5),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 7,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                icon: Icon(
                  widget.audioEnabled ? Icons.volume_up : Icons.volume_off,
                  size: 16,
                ),
                label: Text(
                  widget.audioEnabled ? 'Suara Aktif' : 'Suara Mati',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              IconButton(
                onPressed: widget.onOpenSettings,
                tooltip: 'Pengaturan Server & Depo',
                style: IconButton.styleFrom(
                  backgroundColor: const Color(0x99064E3B),
                  foregroundColor: const Color(0xFFECFDF5),
                ),
                icon: const Icon(Icons.settings, size: 18),
              ),
              if (widget.onToggleFullscreen != null) ...[
                const SizedBox(width: 4),
                IconButton(
                  onPressed: widget.onToggleFullscreen,
                  tooltip: 'Layar Penuh',
                  style: IconButton.styleFrom(
                    backgroundColor: const Color(0x99064E3B),
                    foregroundColor: const Color(0xFFECFDF5),
                  ),
                  icon: const Icon(Icons.fullscreen, size: 20),
                ),
              ],
              const SizedBox(width: 14),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _timeText,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 25,
                      fontWeight: FontWeight.w800,
                      height: 1.1,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _dateText,
                    style: const TextStyle(
                      color: Color(0xFFD1FAE5),
                      fontSize: 12.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
