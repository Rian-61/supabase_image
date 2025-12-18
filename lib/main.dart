import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'pages/home_page.dart';

const supabaseUrl = 'https://tcofydkmkpgbkpaabbxk.supabase.co';
const supabaseAnonKey = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSI
                         sInJlZiI6InRjb2Z5ZGtta3BnYmtwYWFiYnhrIiwicm9sZSI6ImFub24iLCJ
                         pYXQiOjE3NjU5NzA0MDIsImV4cCI6MjA4MTU0NjQwMn0.33wp-NgXVOJophU
                         sSvmEaC02XK5_s_1Uny1kZ2o55KY';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: supabaseUrl,
    anonKey: supabaseAnonKey,
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Supabase Foto',
      home: MyHomePage(),
    );
  }
}
