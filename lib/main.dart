import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'screens/home_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://virmtfnmswaafyzflrbr.supabase.co',
    anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InZpcm10Zm5tc3dhYWZ5emZscmJyIiwicm9sZSI6ImFub24iLCJpYXQiOjE3Nzg5MTUxNjYsImV4cCI6MjA5NDQ5MTE2Nn0.4Kx_et-QhV3fpsmWFC0kgLpIWjcMuoTd7Zz__CjKi1M',
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AnonBoard',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: const Color(0xFF1E4620), 
        scaffoldBackgroundColor: const Color(0xFFF0F4F8),
      ),
      home: const HomeScreen(), 
    );
  }
}