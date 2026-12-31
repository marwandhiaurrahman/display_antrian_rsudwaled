import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import '../models/farmasi_queue.dart';
import '../services/app_update_service.dart';
import '../services/farmasi_api_service.dart';
import '../services/queue_audio_service.dart';
import '../services/settings_service.dart';
import '../widgets/display_footer.dart';
import '../widgets/display_header.dart';
import '../widgets/queue_call_column.dart';
import '../widgets/settings_dialog.dart';
import '../widgets/update_dialog.dart';
import '../widgets/video_and_info_column.dart';

class DisplayAntrianFarmasiScreen extends StatefulWidget {
  const DisplayAntrianFarmasiScreen({super.key});

  @override
  State<DisplayAntrianFarmasiScreen> createState() =>
      _DisplayAntrianFarmasiScreenState();
}

class _DisplayAntrianFarmasiScreenState
    extends State<DisplayAntrianFarmasiScreen> {
  final FarmasiApiService _apiService = FarmasiApiService();
  final AppUpdateService _updateService = AppUpdateService();
  final SettingsService _settingsService = SettingsService();
  final QueueAudioService _audioService = QueueAudioService();

  AppSettings _settings = const AppSettings(
    baseUrl: SettingsService.defaultBaseUrl,
    lantai: SettingsService.defaultLantai,
  );
  FarmasiQueuePayload _queue = FarmasiQueuePayload.empty();
  List<String> _videos = const [];

  bool _isConnected = false;
  bool _isCalling = false;
  bool _audioEnabled = true;
  bool _isFullscreen = false;
  String? _lastError;

  Timer? _pollTimer;
  Timer? _videoRefreshTimer;
  bool _isFetching = false;

  @override
  void initState() {
    super.initState();
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    final loaded = await _settingsService.load();
    if (!mounted) return;
    setState(() {
      _settings = loaded;
      _videos = _apiService.buildVideoUrls(loaded.baseUrl);
    });
    await Future.wait([
      _fetchQueue(),
      _refreshVideos(),
    ]);
    _startPolling();
    unawaited(_checkForUpdate(baseUrl: loaded.baseUrl, silent: true));
  }

  Future<void> _checkForUpdate({
    required String baseUrl,
    bool silent = false,
  }) async {
    try {
      final info = await _updateService.checkForUpdate(baseUrl: baseUrl);
      if (!mounted) return;

      if (info != null && info.hasUpdate) {
        await showDialog<void>(
          context: context,
          barrierDismissible: !info.forceUpdate,
          builder: (_) => UpdateDialog(
            info: info,
            updateService: _updateService,
          ),
        );
      } else if (!silent) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              info == null
                  ? 'Informasi versi belum tersedia di server.'
                  : 'Aplikasi sudah versi terbaru (v${info.currentVersion}).',
            ),
            backgroundColor: const Color(0xFF065F46),
          ),
        );
      }
    } catch (e) {
      if (!mounted || silent) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Gagal mengecek update: ${e.toString().replaceFirst('Exception: ', '')}',
          ),
          backgroundColor: const Color(0xFF7F1D1D),
        ),
      );
    }
  }

  void _startPolling() {
    _pollTimer?.cancel();
    _pollTimer = Timer.periodic(const Duration(seconds: 3), (_) {
      _fetchQueue();
    });

    _videoRefreshTimer?.cancel();
    _videoRefreshTimer = Timer.periodic(const Duration(minutes: 10), (_) {
      _refreshVideos();
    });
  }

  Future<void> _refreshVideos() async {
    final urls = await _apiService.fetchVideoUrls(baseUrl: _settings.baseUrl);
    if (!mounted) return;
    setState(() {
      _videos = urls;
    });
  }

  Future<void> _fetchQueue() async {
    if (_isFetching || !mounted) return;
    _isFetching = true;

    try {
      final data = await _apiService.fetchQueue(
        baseUrl: _settings.baseUrl,
        lantai: _settings.lantai,
      );

      if (!mounted) return;
      setState(() {
        _queue = data;
        _isConnected = true;
        _lastError = null;
      });

      if (data.statusPanggil == 1 && !_isCalling && data.kodePanggil != '-') {
        _triggerCall(data);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isConnected = false;
        _lastError = e.toString();
      });
    } finally {
      _isFetching = false;
    }
  }

  Future<void> _triggerCall(FarmasiQueuePayload data) async {
    setState(() {
      _isCalling = true;
    });

    try {
      await _apiService.markCalled(
        baseUrl: _settings.baseUrl,
        kodePanggil: data.kodePanggil,
      );
      await _audioService.announceNumber(data.nomorPanggil);
    } catch (_) {
      // Tetap lanjutkan agar layar display tidak terhenti.
    } finally {
      if (mounted) {
        setState(() {
          _isCalling = false;
        });
      }
    }
  }

  void _toggleAudio() {
    setState(() {
      _audioEnabled = !_audioEnabled;
      _audioService.enabled = _audioEnabled;
    });
  }

  void _toggleFullscreen() {
    setState(() {
      _isFullscreen = !_isFullscreen;
    });
    if (_isFullscreen) {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    } else {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    }
  }

  Future<void> _openSettings() async {
    final updated = await showDialog<AppSettings>(
      context: context,
      builder: (_) => SettingsDialog(
        initialSettings: _settings,
        onTestBell: () => _audioService.testBell(),
        onCheckUpdate: (url) => _checkForUpdate(baseUrl: url),
      ),
    );

    if (updated == null || !mounted) return;
    await _settingsService.save(updated);
    setState(() {
      _settings = updated;
      _videos = _apiService.buildVideoUrls(updated.baseUrl);
      _lastError = null;
    });
    await Future.wait([
      _fetchQueue(),
      _refreshVideos(),
    ]);
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    _videoRefreshTimer?.cancel();
    _apiService.dispose();
    _updateService.dispose();
    _audioService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFF022C22), // emerald-950
              Color(0xFF042F2E), // teal-950
              Color(0xFF020617), // slate-950
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              DisplayHeader(
                depoLabel: _settings.depoLabel,
                isCalling: _isCalling,
                isConnected: _isConnected,
                audioEnabled: _audioEnabled,
                onToggleAudio: _toggleAudio,
                onOpenSettings: _openSettings,
                onToggleFullscreen: _toggleFullscreen,
              ),
              if (!_isConnected && _lastError != null)
                Container(
                  width: double.infinity,
                  color: const Color(0xFF7F1D1D),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 4,
                  ),
                  child: Text(
                    'Menghubungkan ulang ke ${_settings.baseUrl} ... ($_lastError)',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Color(0xFFFECACA),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: QueueCallColumn(
                          variant: QueueColumnVariant.nonRacikan,
                          icon: Icons.medication,
                          callTitle: 'PANGGILAN NON-RACIKAN',
                          listTitle: 'DAFTAR ANTRIAN NON-RACIKAN',
                          currentNumber: _queue.nomorNonRacikan,
                          currentName: _queue.namaNonRacikan,
                          items: _queue.daftarNonRacikan,
                          emptyText: 'Tidak ada antrian non-racikan',
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: QueueCallColumn(
                          variant: QueueColumnVariant.racikan,
                          icon: Icons.science,
                          callTitle: 'PANGGILAN RACIKAN',
                          listTitle: 'DAFTAR ANTRIAN RACIKAN',
                          currentNumber: _queue.nomorRacikan,
                          currentName: _queue.namaRacikan,
                          items: _queue.daftarRacikan,
                          emptyText: 'Tidak ada antrian racikan',
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: VideoAndInfoColumn(
                          videos: _videos,
                          totalAntrian: _queue.totalAntrian,
                          menungguNonRacik: _queue.daftarNonRacikan.length,
                          menungguRacik: _queue.daftarRacikan.length,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const DisplayFooter(),
            ],
          ),
        ),
      ),
    );
  }
}
