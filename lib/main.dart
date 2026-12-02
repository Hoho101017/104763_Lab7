

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'screens/login.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://hhlypeqidcfaiytyoaxk.supabase.co',
    publishableKey: 'sb_publishable_GUYmaF1j824xTpAsZa6PoA_DaT0IbOd',
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'ServiceHub',

      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),

      // Default page
      home: const LoginScreen(),

      // Named route for logout
      routes: {
        '/login': (context) => const LoginScreen(),
      },
    );
  }

}
