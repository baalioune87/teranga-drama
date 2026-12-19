import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

/// Forfaits Teranga Drama (FCFA).
enum Plan {
  decouverte(title: 'Découverte', priceFcfa: 500, perMonth: false,
      screens: 1, quality: 'HD 720p', withAds: true),
  populaire(title: 'Populaire', priceFcfa: 1000, perMonth: true,
      screens: 2, quality: 'Full HD 1080p', withAds: false),
  famille(title: 'Famille', priceFcfa: 2500, perMonth: true,
      screens: 4, quality: '4K', withAds: false);

  const Plan({
    required this.title,
    required this.priceFcfa,
    required this.perMonth,
    required this.screens,
    required this.quality,
    required this.withAds,
  });

  final String title;
  final int priceFcfa;
  final bool perMonth; // false = hebdomadaire
  final int screens;
  final String quality;
  final bool withAds;

  String get label => perMonth ? 'FCFA/mois' : 'FCFA/sem.';
}

/// Moyens de paiement locaux.
enum PaymentMethod { wave, orangeMoney, freeMoney }

extension PaymentMethodX on PaymentMethod {
  String get name => switch (this) {
        PaymentMethod.wave => 'Wave',
        PaymentMethod.orangeMoney => 'Orange Money',
        PaymentMethod.freeMoney => 'Free Money',
      };

  /// URL de paiement / deep link — à remplacer par l'intégration réelle
  /// de l'API du fournisseur (Wave Checkout, OM API via merchant, etc.).
  String checkoutUrl(Plan plan) => switch (this) {
        PaymentMethod.wave =>
          'https://pay.wave.com/c_momosn/?amount=${plan.priceFcfa}',
        PaymentMethod.orangeMoney =>
          'https://api.orange.com/orange-money-webpay/sn/v1/webpayment?amount=${plan.priceFcfa}',
        PaymentMethod.freeMoney =>
          'https://www.sentmoney.sn/pay?amount=${plan.priceFcfa}',
      };
}

/// Gère l'abonnement de l'utilisateur (Firestore) et le paiement.
class SubscriptionService extends ChangeNotifier {
  final _db = FirebaseFirestore.instance;

  Plan _current = Plan.decouverte;
  Plan get current => _current;

  bool _isSubscribed = false;
  bool get isSubscribed => _isSubscribed;

  Future<void> loadForUser(String uid) async {
    final snap = await _db.collection('users').doc(uid).get();
    final plan = snap.data()?['plan'] as String?;
    final expires = snap.data()?['planExpiresAt'] as Timestamp?;
    _current = Plan.values.firstWhere((p) => p.title == plan,
        orElse: () => Plan.decouverte);
    _isSubscribed = expires != null && expires.toDate().isAfter(DateTime.now());
    notifyListeners();
  }

  /// Lance le paiement puis enregistre l'abonnement après confirmation
  /// du webhook / callback du fournisseur.
  Future<String> subscribe({
    required String uid,
    required Plan plan,
    required PaymentMethod method,
  }) async {
    // 1) Ouvrir le tunnel de paiement (Checkout URL à ouvrir via url_launcher
    //    côté UI ; ici on retourne l'URL au widget appelant).
    final url = method.checkoutUrl(plan);

    // 2) Après confirmation du paiement (webhook serveur recommandé),
    //    activer l'abonnement :
    // await activate(uid, plan);
    return url;
  }

  /// Appelé par le callback/serveur une fois le paiement confirmé.
  Future<void> activate(String uid, Plan plan) async {
    final duration =
        plan.perMonth ? const Duration(days: 30) : const Duration(days: 7);
    await _db.collection('users').doc(uid).update({
      'plan': plan.title,
      'planExpiresAt': Timestamp.fromDate(DateTime.now().add(duration)),
    });
    _current = plan;
    _isSubscribed = true;
    notifyListeners();
  }

  Future<void> cancel(String uid) async {
    await _db.collection('users').doc(uid).update({
      'plan': 'free',
      'planExpiresAt': null,
    });
    _isSubscribed = false;
    notifyListeners();
  }
}
