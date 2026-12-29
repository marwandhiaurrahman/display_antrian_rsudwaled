import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'screens/display_antrian_farmasi_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);
  runApp(const DisplayAntrianApp());
}

class DisplayAntrianApp extends StatelessWidget {
  const DisplayAntrianApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Display Antrian Farmasi - RSUD Waled',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF047857),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const DisplayAntrianFarmasiScreen(),
    );
  }
}
