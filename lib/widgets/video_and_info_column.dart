import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:video_player/video_player.dart';

class VideoAndInfoColumn extends StatefulWidget {
  const VideoAndInfoColumn({
    super.key,
    required this.videos,
    required this.totalAntrian,
    required this.menungguNonRacik,
    required this.menungguRacik,
  });

  final List<String> videos;
  final int totalAntrian;
  final int menungguNonRacik;
  final int menungguRacik;

  @override
  State<VideoAndInfoColumn> createState() => _VideoAndInfoColumnState();
}

class _VideoAndInfoColumnState extends State<VideoAndInfoColumn> {
  VideoPlayerController? _controller;
  int _currentIndex = 0;
  bool _videoError = false;
  bool _muted = true;
  bool _initializing = false;

  @override
  void initState() {
    super.initState();
    _initVideo(_currentIndex);
  }

  @override
  void didUpdateWidget(covariant VideoAndInfoColumn oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!listEquals(oldWidget.videos, widget.videos)) {
      if (widget.videos.isEmpty) return;
      final currentUrl = oldWidget.videos.isNotEmpty
          ? oldWidget.videos[_currentIndex % oldWidget.videos.length]
          : null;
      final newIndex = currentUrl != null ? widget.videos.indexOf(currentUrl) : -1;
      if (newIndex != -1) {
        _currentIndex = newIndex;
      } else {
        _currentIndex = 0;
        _initVideo(0);
      }
    }
  }

  Future<void> _initVideo(int index) async {
    if (widget.videos.isEmpty || _initializing) return;
    _initializing = true;

    final prev = _controller;
    prev?.removeListener(_handleVideoListener);

    final url = widget.videos[index % widget.videos.length];
    final nextController = VideoPlayerController.networkUrl(Uri.parse(url));

    try {
      await nextController.initialize();
      await nextController.setVolume(_muted ? 0.0 : 1.0);
      await nextController.play();
      nextController.addListener(_handleVideoListener);

      if (!mounted) {
        await nextController.dispose();
        _initializing = false;
        return;
      }

      setState(() {
        _controller = nextController;
        _videoError = false;
      });
      await prev?.dispose();
    } catch (_) {
      await nextController.dispose();
      if (mounted) {
        setState(() {
          _controller = null;
          _videoError = true;
        });
      }
      await prev?.dispose();
    } finally {
      _initializing = false;
    }
  }

  void _handleVideoListener() {
    final c = _controller;
    if (c == null || !c.value.isInitialized) return;
    if (c.value.position >= c.value.duration &&
        c.value.duration > Duration.zero &&
        !_initializing) {
      _nextVideo();
    }
  }

  void _nextVideo() {
    if (widget.videos.isEmpty) return;
    _currentIndex = (_currentIndex + 1) % widget.videos.length;
    _initVideo(_currentIndex);
  }

  void _toggleMute() {
    setState(() {
      _muted = !_muted;
    });
    _controller?.setVolume(_muted ? 0.0 : 1.0);
  }

  @override
  void dispose() {
    _controller?.removeListener(_handleVideoListener);
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Video Edukasi Card
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: const Color(0xFF0F172A),
            borderRadius: BorderRadius.circular(14),
            boxShadow: const [
              BoxShadow(
                color: Colors.black26,
                blurRadius: 12,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: AspectRatio(
              aspectRatio: 16 / 9,
              child: _buildVideoContent(),
            ),
          ),
        ),
        const SizedBox(height: 10),
        // Informasi Antrian Hari Ini
        Expanded(
          child: Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black26,
                  blurRadius: 12,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                Container(
                  width: double.infinity,
                  color: const Color(0xFF0F172A),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.info_outline, color: Colors.white, size: 18),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'INFORMASI ANTRIAN HARI INI',
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 13.5,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: _StatTile(
                                value: widget.totalAntrian,
                                label: 'TOTAL RESEP',
                                backgroundColor: const Color(0xFFECFDF5),
                                foregroundColor: const Color(0xFF065F46),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _StatTile(
                                value: widget.menungguNonRacik,
                                label: 'ANTRI NON-RACIK',
                                backgroundColor: const Color(0xFFF0F9FF),
                                foregroundColor: const Color(0xFF0369A1),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _StatTile(
                                value: widget.menungguRacik,
                                label: 'ANTRI RACIKAN',
                                backgroundColor: const Color(0xFFFFFBEB),
                                foregroundColor: const Color(0xFFB45309),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF8FAFC),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: const Color(0xFFE2E8F0)),
                          ),
                          child: const Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                Icons.campaign,
                                color: Color(0xFF059669),
                                size: 20,
                              ),
                              SizedBox(width: 8),
                              Expanded(
                                child: Text.rich(
                                  TextSpan(
                                    style: TextStyle(
                                      color: Color(0xFF334155),
                                      fontSize: 13,
                                      height: 1.4,
                                    ),
                                    children: [
                                      TextSpan(
                                        text:
                                            'Mohon menunggu dengan tenang hingga ',
                                      ),
                                      TextSpan(
                                        text: 'Nomor Antrian',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w800,
                                          color: Color(0xFF0F172A),
                                        ),
                                      ),
                                      TextSpan(text: ' & '),
                                      TextSpan(
                                        text: 'Nama Anda',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w800,
                                          color: Color(0xFF0F172A),
                                        ),
                                      ),
                                      TextSpan(
                                        text:
                                            ' dipanggil oleh petugas farmasi.',
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildVideoContent() {
    final c = _controller;
    if (c != null && c.value.isInitialized) {
      return Stack(
        fit: StackFit.expand,
        children: [
          FittedBox(
            fit: BoxFit.cover,
            child: SizedBox(
              width: c.value.size.width,
              height: c.value.size.height,
              child: VideoPlayer(c),
            ),
          ),
          Positioned(
            right: 6,
            bottom: 6,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _MiniOverlayButton(
                  icon: _muted ? Icons.volume_off : Icons.volume_up,
                  onTap: _toggleMute,
                ),
                const SizedBox(width: 4),
                _MiniOverlayButton(
                  icon: Icons.skip_next,
                  onTap: _nextVideo,
                ),
              ],
            ),
          ),
        ],
      );
    }

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF064E3B), Color(0xFF0F172A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              'assets/images/logo_rsudwaled.png',
              height: 56,
              width: 56,
              fit: BoxFit.contain,
            ),
            const SizedBox(height: 10),
            const Text(
              'RSUD WALED KABUPATEN CIREBON',
              style: TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.6,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              _videoError
                  ? 'Video edukasi belum tersedia di perangkat ini'
                  : 'Memuat video edukasi...',
              style: const TextStyle(
                color: Color(0xFF94A3B8),
                fontSize: 11.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.value,
    required this.label,
    required this.backgroundColor,
    required this.foregroundColor,
  });

  final int value;
  final String label;
  final Color backgroundColor;
  final Color foregroundColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 14),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            '$value',
            style: TextStyle(
              color: foregroundColor,
              fontSize: 32,
              fontWeight: FontWeight.w900,
              height: 1.0,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: foregroundColor,
              fontSize: 10.5,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniOverlayButton extends StatelessWidget {
  const _MiniOverlayButton({
    required this.icon,
    required this.onTap,
  });

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.black54,
      borderRadius: BorderRadius.circular(6),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(6),
        child: Padding(
          padding: const EdgeInsets.all(5),
          child: Icon(icon, color: Colors.white, size: 16),
        ),
      ),
    );
  }
}
