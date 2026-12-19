import 'package:flutter/material.dart';
import 'package:provider/provider.dart' as p;
import '../services/auth_service.dart';

/// Écran de connexion par numéro de téléphone sénégalais (+221).
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _phoneCtrl = TextEditingController();
  final _codeCtrl = TextEditingController();
  bool _codeSent = false;
  String _message = '';

  @override
  Widget build(BuildContext context) {
    final auth = p.Provider.of<AuthService>(context);
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),
              const Text('TERANGA DRAMA 🇸🇳',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFFDCB46))),
              const SizedBox(height: 8),
              const Text('Les dramas sénégalais, en Wolof et en Français',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white70)),
              const Spacer(),
              TextField(
                controller: _phoneCtrl,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  prefixText: '+221 ',
                  labelText: 'Numéro de téléphone',
                  hintText: '77 123 45 67',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              if (_codeSent) ...[
                TextField(
                  controller: _codeCtrl,
                  keyboardType: TextInputType.number,
                  maxLength: 6,
                  decoration: const InputDecoration(
                    labelText: 'Code SMS à 6 chiffres',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () async {
                    try {
                      await auth.verifyCode(_codeCtrl.text.trim());
                    } catch (e) {
                      setState(() => _message = 'Code invalide, réessayez.');
                    }
                  },
                  child: const Text('Se connecter'),
                ),
              ] else
                ElevatedButton(
                  onPressed: () async {
                    final raw = _phoneCtrl.text.replaceAll(' ', '');
                    final phone = '+221$raw';
                    await auth.sendCode(
                      phone: phone,
                      onCodeSent: (m) =>
                          setState(() { _codeSent = true; _message = m; }),
                      onError: (e) => setState(() => _message = e),
                    );
                  },
                  child: const Text('Recevoir le code SMS'),
                ),
              if (_message.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(_message,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white70)),
                ),
              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }
}
