import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../services/auth_service.dart';
import '../services/subscription_service.dart';
import 'package:provider/provider.dart' as p;

/// Écran profil : forfait actif, résiliation, déconnexion.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = p.Provider.of<AuthService>(context);
    final subs = p.Provider.of<SubscriptionService>(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Mon profil')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        const CircleAvatar(
          radius: 36,
          backgroundColor: TerangaTheme.yellow,
          child: Icon(Icons.person, color: Colors.black, size: 36),
        ),
        const SizedBox(height: 12),
        Center(child: Text(auth.user?.phoneNumber ?? '')),
        const SizedBox(height: 24),
        ListTile(
          leading: const Icon(Icons.workspace_premium,
              color: TerangaTheme.yellow),
          title: const Text('Forfait actuel'),
          subtitle: Text(subs.isSubscribed
              ? '${subs.current.title} — actif'
              : 'Aucun abonnement (essai gratuit E2-E5)'),
        ),
        ListTile(
          leading: const Icon(Icons.cancel_outlined, color: TerangaTheme.red),
          title: const Text('Résilier l\'abonnement'),
          onTap: () => subs.cancel(auth.user!.uid),
        ),
        ListTile(
          leading: const Icon(Icons.logout),
          title: const Text('Se déconnecter'),
          onTap: () => auth.signOut(),
        ),
      ]),
    );
  }
}
