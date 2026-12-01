
import 'package:material_ui/material_ui.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'firebase_options.dart';
import 'features/services/screens/directory_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(
    const ProviderScope(
      child: MamZenApp(),
    ),
  );
}

class MamZenApp extends StatelessWidget {
  const MamZenApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'MamZen',
      theme: ThemeData(
        colorScheme: .fromSeed(
          seedColor: const Color(0xFFF0668A),
        ),
        useMaterial3: true,
      ),
      home: const DirectoryScreen(),
    );
  }
}
