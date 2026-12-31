import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/farmasi_queue.dart';

class FarmasiApiService {
  FarmasiApiService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;
  static const Duration _timeout = Duration(seconds: 8);

  String normalizeBaseUrl(String rawUrl) {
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

  Future<FarmasiQueuePayload> fetchQueue({
    required String baseUrl,
    required int lantai,
  }) async {
    final normalized = normalizeBaseUrl(baseUrl);
    final uri = Uri.parse('$normalized/displaynomorfarmasi/$lantai');

    final response = await _client.get(
      uri,
      headers: {'Accept': 'application/json'},
    ).timeout(_timeout);

    if (response.statusCode != 200) {
      throw Exception('HTTP ${response.statusCode} dari server SIRAMAH');
    }

    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic>) {
      throw Exception('Format respons tidak valid');
    }

    final payload = decoded['response'];
    if (payload is! Map<String, dynamic>) {
      throw Exception('Data antrian kosong atau tidak valid');
    }

    return FarmasiQueuePayload.fromJson(payload);
  }

  Future<void> markCalled({
    required String baseUrl,
    required String kodePanggil,
  }) async {
    final normalized = normalizeBaseUrl(baseUrl);
    final uri = Uri.parse('$normalized/panggilnomorfarmasi').replace(
      queryParameters: {'kodebooking': kodePanggil},
    );

    final response = await _client.get(
      uri,
      headers: {'Accept': 'application/json'},
    ).timeout(_timeout);

    if (response.statusCode != 200) {
      throw Exception('Gagal memperbarui status panggilan (HTTP ${response.statusCode})');
    }
  }

  /// Mengambil daftar URL video edukasi dari server SIRAMAH.
  /// Jika endpoint belum tersedia atau gagal, otomatis fallback ke daftar default.
  Future<List<String>> fetchVideoUrls({required String baseUrl}) async {
    final normalized = normalizeBaseUrl(baseUrl);
    final uri = Uri.parse('$normalized/api/display-videos');

    try {
      final response = await _client.get(
        uri,
        headers: {'Accept': 'application/json'},
      ).timeout(_timeout);

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        final rawList = _extractVideoList(decoded);
        final resolved = rawList
            .map((e) => _resolveVideoUrl(normalized, e))
            .where((e) => e.isNotEmpty)
            .toList();
        if (resolved.isNotEmpty) {
          return resolved;
        }
      }
    } catch (_) {
      // Fallback ke daftar default jika endpoint belum tersedia atau gangguan jaringan.
    }

    return buildVideoUrls(normalized);
  }

  List<String> _extractVideoList(dynamic decoded) {
    dynamic candidate;
    if (decoded is List) {
      candidate = decoded;
    } else if (decoded is Map<String, dynamic>) {
      final responseField = decoded['response'];
      if (responseField is List) {
        candidate = responseField;
      } else if (responseField is Map<String, dynamic>) {
        candidate = responseField['videos'] ?? responseField['data'];
      } else {
        candidate = decoded['videos'] ?? decoded['data'];
      }
    }

    if (candidate is! List) return const [];

    return candidate
        .map((item) {
          if (item is String) return item;
          if (item is Map<String, dynamic>) {
            return item['url']?.toString() ?? item['path']?.toString() ?? '';
          }
          return '';
        })
        .where((s) => s.trim().isNotEmpty)
        .toList();
  }

  String _resolveVideoUrl(String baseUrl, String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return '';
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return trimmed;
    }
    if (trimmed.startsWith('/')) {
      return '$baseUrl$trimmed';
    }
    return '$baseUrl/$trimmed';
  }

  List<String> buildVideoUrls(String baseUrl) {
    final normalized = normalizeBaseUrl(baseUrl);
    return [
      '$normalized/bpjs/6.mp4',
      '$normalized/bpjs/0.mp4',
      '$normalized/bpjs/video/1.mp4',
      '$normalized/bpjs/video/2.mp4',
      '$normalized/bpjs/video/3.mp4',
      '$normalized/bpjs/video/4.mp4',
      '$normalized/bpjs/video/5.mp4',
      '$normalized/bpjs/video/7.mp4',
      '$normalized/bpjs/video/8.mp4',
      '$normalized/bpjs/video/9.mp4',
      '$normalized/bpjs/video/10.mp4',
      '$normalized/bpjs/video/11.mp4',
      '$normalized/bpjs/video/12.mp4',
      '$normalized/bpjs/video/13.mp4',
      '$normalized/bpjs/video/14.mp4',
      '$normalized/bpjs/video/15.mp4',
      '$normalized/bpjs/video/16.mp4',
    ];
  }

  void dispose() {
    _client.close();
  }
}
