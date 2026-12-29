import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/farmasi_queue.dart';

class FarmasiApiService {
  FarmasiApiService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;
  static const Duration _timeout = Duration(seconds: 8);

  String normalizeBaseUrl(String rawUrl) {
    var trimmed = rawUrl.trim();
    if (trimmed.isEmpty) return 'http://siramah.test';
    while (trimmed.endsWith('/')) {
      trimmed = trimmed.substring(0, trimmed.length - 1);
    }
    if (!trimmed.startsWith('http://') && !trimmed.startsWith('https://')) {
      trimmed = 'http://$trimmed';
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
