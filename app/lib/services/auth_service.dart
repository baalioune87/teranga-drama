import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

/// Authentification par numéro de téléphone (SMS) — adaptée au Sénégal
/// (+221). Firestore stocke le profil et le statut d'abonnement.
class AuthService extends ChangeNotifier {
  final _auth = FirebaseAuth.instance;
  final _db = FirebaseFirestore.instance;

  String? _verificationId;
  User? get user => _auth.currentUser;
  bool get isConnected => user != null;

  Future<void> sendCode({
    required String phone, // ex: +221771234567
    required void Function(String msg) onCodeSent,
    required void Function(String err) onError,
  }) async {
    await _auth.verifyPhoneNumber(
      phoneNumber: phone,
      timeout: const Duration(seconds: 60),
      verificationCompleted: (cred) async {
        await _auth.signInWithCredential(cred);
        await _ensureProfile();
        notifyListeners();
      },
      verificationFailed: (e) => onError('Échec de vérification : ${e.message}'),
      codeSent: (verificationId, _) {
        _verificationId = verificationId;
        onCodeSent('Code envoyé au $phone');
      },
      codeAutoRetrievalTimeout: (_) {},
    );
  }

  Future<void> verifyCode(String smsCode) async {
    final cred = PhoneAuthProvider.credential(
      verificationId: _verificationId!,
      smsCode: smsCode,
    );
    await _auth.signInWithCredential(cred);
    await _ensureProfile();
    notifyListeners();
  }

  Future<void> signOut() async {
    await _auth.signOut();
    notifyListeners();
  }

  /// Crée le profil Firestore à la première connexion.
  Future<void> _ensureProfile() async {
    final u = user;
    if (u == null) return;
    final ref = _db.collection('users').doc(u.uid);
    final snap = await ref.get();
    if (!snap.exists) {
      await ref.set({
        'phone': u.phoneNumber,
        'createdAt': FieldValue.serverTimestamp(),
        'plan': 'free', // free | decouverte | populaire | famille
        'planExpiresAt': null,
      });
    }
  }
}
