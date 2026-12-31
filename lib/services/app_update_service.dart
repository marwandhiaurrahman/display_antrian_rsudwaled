import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:open_filex/open_filex.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider/path_provider.dart';

class AppUpdateInfo {
  const AppUpdateInfo({
    required this.version,
    required this.buildNumber,
    required this.apkUrl,
    required this.releaseNotes,
    required this.forceUpdate,
    required this.currentVersion,
    required this.currentBuildNumber,
  });

  final String version;
  final int buildNumber;
  final String apkUrl;
  final String releaseNotes;
  final bool forceUpdate;
  final String currentVersion;
  final int currentBuildNumber;

  bool get hasUpdate => buildNumber > currentBuildNumber;
}

class AppUpdateService {
  AppUpdateService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;
  static const Duration _timeout = Duration(seconds: 10);

  String _normalizeBaseUrl(String rawUrl) {
    var trimmed = rawUrl.trim();
    if (trimmed.isEmpty) return 'https://siramah.rsudwaled.com';
    while (trimmed.endsWith('/')) {
      trimmed = trimmed.substring(0, trimmed.length - 1);
    }
    if (!trimmed.startsWith('http://') && !trimmed.startsWith('https://')) {
      trimmed = 'https://$trimmed';
    }
    return trimmed;
  }

  /// Mengecek apakah ada versi APK terbaru di server SIRAMAH
  /// melalui file statis `/display-farmasi/version.json`.
  Future<AppUpdateInfo?> checkForUpdate({required String baseUrl}) async {
    final normalized = _normalizeBaseUrl(baseUrl);
    final uri = Uri.parse('$normalized/display-farmasi/version.json').replace(
      queryParameters: {'t': DateTime.now().millisecondsSinceEpoch.toString()},
    );

    final response = await _client.get(
      uri,
      headers: {
        'Accept': 'application/json',
        'Cache-Control': 'no-cache',
      },
    ).timeout(_timeout);

    if (response.statusCode != 200) {
      throw Exception('Gagal mengecek versi (HTTP ${response.statusCode})');
    }

    final decoded = jsonDecode(response.body);
    Map<String, dynamic>? data;
    if (decoded is Map<String, dynamic>) {
      if (decoded['response'] is Map<String, dynamic>) {
        data = decoded['response'] as Map<String, dynamic>;
      } else {
        data = decoded;
      }
    }
    if (data == null) {
      throw Exception('Format version.json tidak valid');
    }

    final info = await PackageInfo.fromPlatform();
    final currentBuild = int.tryParse(info.buildNumber) ?? 0;
    final remoteBuild = int.tryParse('${data['build_number'] ?? 0}') ?? 0;
    final remoteVersion = data['version']?.toString().trim() ?? '';
    final rawApkUrl = data['apk_url']?.toString().trim() ?? '';
    final releaseNotes = data['release_notes']?.toString().trim() ?? '';
    final forceUpdate = data['force_update'] == true;

    if (rawApkUrl.isEmpty || remoteVersion.isEmpty) {
      return null;
    }

    final resolvedApkUrl = (rawApkUrl.startsWith('http://') ||
            rawApkUrl.startsWith('https://'))
        ? rawApkUrl
        : rawApkUrl.startsWith('/')
            ? '$normalized$rawApkUrl'
            : '$normalized/$rawApkUrl';

    return AppUpdateInfo(
      version: remoteVersion,
      buildNumber: remoteBuild,
      apkUrl: resolvedApkUrl,
      releaseNotes: releaseNotes,
      forceUpdate: forceUpdate,
      currentVersion: info.version,
      currentBuildNumber: currentBuild,
    );
  }

  /// Mendownload APK ke direktori sementara dan menampilkan progres byte.
  Future<File> downloadApk({
    required String apkUrl,
    required void Function(int receivedBytes, int totalBytes) onProgress,
  }) async {
    final request = http.Request('GET', Uri.parse(apkUrl));
    final streamed = await _client.send(request);

    if (streamed.statusCode != 200) {
      throw Exception('Gagal mendownload APK (HTTP ${streamed.statusCode})');
    }

    final totalBytes = streamed.contentLength ?? -1;
    final tempDir = await getTemporaryDirectory();
    final filePath = '${tempDir.path}${Platform.pathSeparator}display_antrian_update.apk';
    final file = File(filePath);
    if (await file.exists()) {
      await file.delete();
    }

    final sink = file.openWrite();
    var received = 0;

    try {
      await for (final chunk in streamed.stream) {
        sink.add(chunk);
        received += chunk.length;
        onProgress(received, totalBytes);
      }
      await sink.flush();
    } finally {
      await sink.close();
    }

    return file;
  }

  /// Membuka installer Android untuk file APK yang sudah didownload.
  Future<OpenResult> installApk(File apkFile) async {
    if (!Platform.isAndroid) {
      throw UnsupportedError('Instalasi APK otomatis hanya didukung di Android.');
    }
    return OpenFilex.open(
      apkFile.path,
      type: 'application/vnd.android.package-archive',
    );
  }

  void dispose() {
    _client.close();
  }
}
