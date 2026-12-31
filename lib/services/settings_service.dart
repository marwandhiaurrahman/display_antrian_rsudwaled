import 'package:shared_preferences/shared_preferences.dart';

class AppSettings {
  const AppSettings({
    required this.baseUrl,
    required this.lantai,
  });

  final String baseUrl;
  final int lantai;

  String get depoLabel => lantai == 2 ? 'DEPO FARMASI 2' : 'DEPO FARMASI 1';
}

class SettingsService {
  static const String _keyBaseUrl = 'siramah_base_url';
  static const String _keyLantai = 'siramah_farmasi_lantai';

  static const String defaultBaseUrl = 'https://siramah.rsudwaled.com';
  static const int defaultLantai = 2;

  Future<AppSettings> load() async {
    final prefs = await SharedPreferences.getInstance();
    final baseUrl = prefs.getString(_keyBaseUrl) ?? defaultBaseUrl;
    final lantai = prefs.getInt(_keyLantai) ?? defaultLantai;
    return AppSettings(
      baseUrl: baseUrl.trim().isEmpty ? defaultBaseUrl : baseUrl.trim(),
      lantai: (lantai == 1 || lantai == 2) ? lantai : defaultLantai,
    );
  }

  Future<void> save(AppSettings settings) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyBaseUrl, settings.baseUrl.trim());
    await prefs.setInt(_keyLantai, settings.lantai);
  }
}
