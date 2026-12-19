import 'package:flutter/material.dart';
import 'package:provider/provider.dart' as p;
import '../core/theme.dart';
import '../services/auth_service.dart';
import '../services/subscription_service.dart';

/// Écran ⑤ Abonnement : forfaits FCFA + paiement Wave / Orange Money / Free Money.
class SubscriptionScreen extends StatefulWidget {
  const SubscriptionScreen({super.key});

  @override
  State<SubscriptionScreen> createState() => _SubscriptionScreenState();
}

class _SubscriptionScreenState extends State<SubscriptionScreen> {
  Plan? _selected = Plan.populaire;
  PaymentMethod _method = PaymentMethod.wave;
  String _status = '';

  @override
  Widget build(BuildContext context) {
    final subs = p.Provider.of<SubscriptionService>(context);
    final auth = p.Provider.of<AuthService>(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Choisir un forfait')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
              'Regardez sans limite les dramas sénégalais et africains. '
              'Sans engagement, résiliable à tout moment.',
              style: TextStyle(color: TerangaTheme.textDim)),
          const SizedBox(height: 16),
          ...Plan.values.map((plan) => _planCard(plan)),
          const SizedBox(height: 16),
          const Text('Payer avec',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Row(children: [
            _methodBtn(PaymentMethod.wave, 'Wave', const Color(0xFF1DC1F2)),
            _methodBtn(PaymentMethod.orangeMoney, 'Orange Money',
                const Color(0xFFFF7900)),
            _methodBtn(PaymentMethod.freeMoney, 'Free Money',
                const Color(0xFFE03131)),
          ]),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: _selected == null
                ? null
                : () async {
                    // Ouvre le tunnel de paiement du fournisseur.
                    final url = await subs.subscribe(
                      uid: auth.user!.uid,
                      plan: _selected!,
                      method: _method,
                    );
                    setState(() => _status =
                        'Paiement ${_method.name} : ouvrez ce lien pour payer '
                        '(${_selected!.priceFcfa} FCFA) :\n$url\n\n'
                        'Après confirmation du paiement, l\'abonnement est '
                        'activé automatiquement.');
                  },
            child: const Text("S'abonner — 7 jours d'essai gratuit"),
          ),
          if (_status.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(_status,
                  style: const TextStyle(color: TerangaTheme.textDim)),
            ),
          const SizedBox(height: 16),
          const Text(
              'Paiement sécurisé · Résiliation en 1 clic depuis votre profil · '
              'Facture disponible par e-mail et WhatsApp.',
              style: TextStyle(fontSize: 11, color: Color(0xFF7B8A99))),
        ],
      ),
    );
  }

  Widget _planCard(Plan plan) {
    final sel = _selected == plan;
    return Card(
      color: sel ? const Color(0xFF171F0D) : TerangaTheme.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
            color: sel ? TerangaTheme.yellow : const Color(0xFF1E2A36)),
      ),
      child: RadioListTile<Plan>(
        value: plan,
        groupValue: _selected,
        onChanged: (v) => setState(() => _selected = v),
        activeColor: TerangaTheme.yellow,
        title: Row(children: [
          Text(plan.title,
              style: const TextStyle(fontWeight: FontWeight.bold)),
          if (plan == Plan.populaire)
            const Padding(
              padding: EdgeInsets.only(left: 8),
              child: Text('Populaire 🔥',
                  style: TextStyle(color: TerangaTheme.yellow, fontSize: 12)),
            ),
        ]),
        subtitle: Text(
            '${plan.priceFcfa} ${plan.label} · ${plan.screens} écran(s) · ${plan.quality}'
            '${plan.withAds ? ' · avec pubs' : ' · sans pubs'}'),
      ),
    );
  }

  Widget _methodBtn(PaymentMethod m, String label, Color color) => Expanded(
        child: Padding(
          padding: const EdgeInsets.only(right: 8),
          child: OutlinedButton(
            style: OutlinedButton.styleFrom(
              side: BorderSide(
                  color: _method == m ? color : const Color(0xFF1E2A36)),
              backgroundColor:
                  _method == m ? color.withOpacity(0.15) : null,
            ),
            onPressed: () => setState(() => _method = m),
            child: Text(label,
                style: TextStyle(
                    color: _method == m ? color : Colors.white70,
                    fontSize: 12, fontWeight: FontWeight.bold)),
          ),
        ),
      );
}
