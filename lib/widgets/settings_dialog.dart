import 'package:material_ui/material_ui.dart';
import '../services/settings_service.dart';

class SettingsDialog extends StatefulWidget {
  const SettingsDialog({
    super.key,
    required this.initialSettings,
    required this.onTestBell,
    required this.onCheckUpdate,
  });

  final AppSettings initialSettings;
  final VoidCallback onTestBell;
  final Future<void> Function(String baseUrl) onCheckUpdate;

  @override
  State<SettingsDialog> createState() => _SettingsDialogState();
}

class _SettingsDialogState extends State<SettingsDialog> {
  late final TextEditingController _urlController;
  late int _selectedLantai;

  @override
  void initState() {
    super.initState();
    _urlController = TextEditingController(text: widget.initialSettings.baseUrl);
    _selectedLantai = widget.initialSettings.lantai;
  }

  @override
  void dispose() {
    _urlController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: const Color(0xFF0F172A),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      title: const Row(
        children: [
          Icon(Icons.settings, color: Color(0xFF34D399)),
          SizedBox(width: 8),
          Text(
            'Pengaturan Display Farmasi',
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
            const Text(
              'URL Server SIRAMAH',
              style: TextStyle(
                color: Color(0xFFCBD5E1),
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 6),
            TextField(
              controller: _urlController,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'https://siramah.rsudwaled.com',
                hintStyle: const TextStyle(color: Color(0xFF64748B)),
                filled: true,
                fillColor: const Color(0xFF1E293B),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: Color(0xFF334155)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: Color(0xFF334155)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: Color(0xFF10B981)),
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Pilih Depo Farmasi',
              style: TextStyle(
                color: Color(0xFFCBD5E1),
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            SegmentedButton<int>(
              style: ButtonStyle(
                foregroundColor: WidgetStateProperty.resolveWith((states) {
                  if (states.contains(WidgetState.selected)) {
                    return const Color(0xFF020617);
                  }
                  return Colors.white;
                }),
                backgroundColor: WidgetStateProperty.resolveWith((states) {
                  if (states.contains(WidgetState.selected)) {
                    return const Color(0xFFFBBF24);
                  }
                  return const Color(0xFF1E293B);
                }),
              ),
              segments: const [
                ButtonSegment<int>(
                  value: 1,
                  label: Text('Depo Farmasi 1'),
                ),
                ButtonSegment<int>(
                  value: 2,
                  label: Text('Depo Farmasi 2'),
                ),
              ],
              selected: {_selectedLantai},
              onSelectionChanged: (selection) {
                setState(() {
                  _selectedLantai = selection.first;
                });
              },
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                OutlinedButton.icon(
                  onPressed: widget.onTestBell,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF34D399),
                    side: const BorderSide(color: Color(0xFF34D399)),
                  ),
                  icon: const Icon(Icons.notifications_active, size: 18),
                  label: const Text('Tes Suara Bel'),
                ),
                OutlinedButton.icon(
                  onPressed: () {
                    final url = _urlController.text.trim();
                    widget.onCheckUpdate(
                      url.isEmpty ? SettingsService.defaultBaseUrl : url,
                    );
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF38BDF8),
                    side: const BorderSide(color: Color(0xFF38BDF8)),
                  ),
                  icon: const Icon(Icons.system_update, size: 18),
                  label: const Text('Cek Update'),
                ),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text(
            'Batal',
            style: TextStyle(color: Color(0xFF94A3B8)),
          ),
        ),
        ElevatedButton(
          onPressed: () {
            final url = _urlController.text.trim();
            Navigator.of(context).pop(
              AppSettings(
                baseUrl: url.isEmpty ? SettingsService.defaultBaseUrl : url,
                lantai: _selectedLantai,
              ),
            );
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF10B981),
            foregroundColor: Colors.white,
          ),
          child: const Text('Simpan & Muat Ulang'),
        ),
      ],
    );
  }
}
