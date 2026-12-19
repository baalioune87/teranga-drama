import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart' as p;

import 'core/theme.dart';
import 'services/auth_service.dart';
import 'services/subscription_service.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(); // options générées par flutterfire configure
  runApp(const TerangaDramaApp());
}

class TerangaDramaApp extends StatelessWidget {
  const TerangaDramaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return p.MultiProvider(
      providers: [
        p.ChangeNotifierProvider(create: (_) => AuthService()),
        p.ChangeNotifierProvider(create: (_) => SubscriptionService()),
      ],
      child: MaterialApp(
        title: 'Teranga Drama',
        debugShowCheckedModeBanner: false,
        theme: TerangaTheme.dark(),
        home: const RootGate(),
      ),
    );
  }
}

class RootGate extends StatelessWidget {
  const RootGate({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = p.Provider.of<AuthService>(context);
    return auth.isConnected ? const HomeScreen() : const LoginScreen();
  }
}
