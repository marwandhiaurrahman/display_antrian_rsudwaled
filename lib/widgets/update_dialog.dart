import 'dart:io';
import 'package:material_ui/material_ui.dart';
import '../services/app_update_service.dart';

class UpdateDialog extends StatefulWidget {
  const UpdateDialog({
    super.key,
    required this.info,
    required this.updateService,
  });

  final AppUpdateInfo info;
  final AppUpdateService updateService;

  @override
  State<UpdateDialog> createState() => _UpdateDialogState();
}

class _UpdateDialogState extends State<UpdateDialog> {
  bool _isDownloading = false;
  bool _isInstalling = false;
  int _receivedBytes = 0;
  int _totalBytes = -1;
  String? _error;

  double? get _progress {
    if (_totalBytes <= 0) return null;
    return (_receivedBytes / _totalBytes).clamp(0.0, 1.0);
  }

  String _formatMb(int bytes) => (bytes / (1024 * 1024)).toStringAsFixed(1);

  Future<void> _startDownloadAndInstall() async {
    if (!Platform.isAndroid) {
      setState(() {
        _error = 'Auto-install APK hanya tersedia pada perangkat Android / Smart TV.';
      });
      return;
    }

    setState(() {
      _isDownloading = true;
      _isInstalling = false;
      _receivedBytes = 0;
      _totalBytes = -1;
      _error = null;
    });

    try {
      final apkFile = await widget.updateService.downloadApk(
        apkUrl: widget.info.apkUrl,
        onProgress: (received, total) {
          if (!mounted) return;
          setState(() {
            _receivedBytes = received;
            _totalBytes = total;
          });
        },
      );

      if (!mounted) return;
      setState(() {
        _isDownloading = false;
        _isInstalling = true;
      });

      final result = await widget.updateService.installApk(apkFile);
      if (!mounted) return;

      if (result.type.name != 'done') {
        setState(() {
          _isInstalling = false;
          _error = 'Gagal membuka installer: ${result.message}';
        });
      } else {
        setState(() {
          _isInstalling = false;
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isDownloading = false;
        _isInstalling = false;
        _error = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final canClose = !_isDownloading && !widget.info.forceUpdate;

    return PopScope(
      canPop: canClose,
      child: AlertDialog(
        backgroundColor: const Color(0xFF0F172A),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        title: const Row(
          children: [
            Icon(Icons.system_update_alt, color: Color(0xFF34D399)),
            SizedBox(width: 8),
            Text(
              'Pembaruan Aplikasi Tersedia',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        content: SizedBox(
          width: 420,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Versi saat ini: v${widget.info.currentVersion} (${widget.info.currentBuildNumber})',
                style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 13),
              ),
              const SizedBox(height: 4),
              Text(
                'Versi terbaru: v${widget.info.version} (${widget.info.buildNumber})',
                style: const TextStyle(
                  color: Color(0xFF34D399),
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (widget.info.releaseNotes.isNotEmpty) ...[
                const SizedBox(height: 12),
                const Text(
                  'Catatan Pembaruan:',
                  style: TextStyle(
                    color: Color(0xFFCBD5E1),
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E293B),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFF334155)),
                  ),
                  child: Text(
                    widget.info.releaseNotes,
                    style: const TextStyle(color: Colors.white, fontSize: 13),
                  ),
                ),
              ],
              if (_isDownloading) ...[
                const SizedBox(height: 16),
                LinearProgressIndicator(
                  value: _progress,
                  backgroundColor: const Color(0xFF1E293B),
                  color: const Color(0xFF10B981),
                  minHeight: 8,
                  borderRadius: BorderRadius.circular(4),
                ),
                const SizedBox(height: 8),
                Text(
                  _totalBytes > 0
                      ? 'Mengunduh... ${_formatMb(_receivedBytes)} / ${_formatMb(_totalBytes)} MB (${(_progress! * 100).toStringAsFixed(0)}%)'
                      : 'Mengunduh... ${_formatMb(_receivedBytes)} MB',
                  style: const TextStyle(
                    color: Color(0xFFCBD5E1),
                    fontSize: 12,
                  ),
                ),
              ],
              if (_isInstalling) ...[
                const SizedBox(height: 16),
                const Text(
                  'Membuka installer Android...',
                  style: TextStyle(color: Color(0xFF34D399), fontSize: 13),
                ),
              ],
              if (_error != null) ...[
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFF450A0A),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFFDC2626)),
                  ),
                  child: Text(
                    _error!,
                    style: const TextStyle(
                      color: Color(0xFFFECACA),
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        actions: [
          if (canClose)
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text(
                'Nanti Saja',
                style: TextStyle(color: Color(0xFF94A3B8)),
              ),
            ),
          ElevatedButton.icon(
            onPressed: (_isDownloading || _isInstalling)
                ? null
                : _startDownloadAndInstall,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF10B981),
              foregroundColor: Colors.white,
            ),
            icon: const Icon(Icons.download, size: 18),
            label: Text(_error != null ? 'Coba Lagi' : 'Download & Install'),
          ),
        ],
      ),
    );
  }
}
