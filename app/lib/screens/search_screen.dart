import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../core/theme.dart';
import '../models/models.dart';
import '../services/catalog_service.dart';
import 'detail_screen.dart';

/// Écran Recherche : recherche temps réel par titre, genre et acteur.
/// Utilise une requête insensible à la casse via `searchKeywords`
/// (tableau de mots-clés normalisés stockés sur chaque série).
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _catalog = CatalogService();
  final _ctrl = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  /// Normalise : minuscules, sans accents (dakar, thiès -> thies).
  static String _normalize(String s) => s
      .toLowerCase()
      .replaceAll(RegExp(r'[àâä]',), 'a')
      .replaceAll(RegExp(r'[éèêë]'), 'e')
      .replaceAll(RegExp(r'[îï]'), 'i')
      .replaceAll(RegExp(r'[ôö]'), 'o')
      .replaceAll(RegExp(r'[ùûü]'), 'u')
      .trim();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _ctrl,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'Rechercher un drama, un genre, un acteur…',
            border: InputBorder.none,
          ),
          onChanged: (v) => setState(() => _query = _normalize(v)),
        ),
        actions: [
          if (_query.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.clear),
              onPressed: () {
                _ctrl.clear();
                setState(() => _query = '');
              },
            ),
        ],
      ),
      body: _query.isEmpty ? const _Suggestions() : _results(),
    );
  }

  Widget _results() {
    final tokens = _query.split(RegExp(r'\s+'))..removeWhere((t) => t.isEmpty);
    return StreamBuilder<QuerySnapshot>(
      // Recherche sur les mots-clés précalculés côté admin :
      // searchKeywords = [titre, cast, genre] normalisés, un mot par entrée.
      // (Firestore n'offre pas de "contains" ; array-contains est la voie
      // simple. Pour une recherche floue complète : Algolia/Elastic.)
      stream: _catalog.searchByTokens(tokens),
      builder: (context, snap) {
        if (!snap.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        // Double filtrage local : chaque token doit matcher un mot-clé.
        final list = snap.data!.docs
            .map(Series.fromDoc)
            .where((s) => tokens.every((t) => _matches(s, t)))
            .toList();
        if (list.isEmpty) {
          return const Center(
            child: Text('Aucun résultat.\nEssayez « romance », « Dakar »…',
                textAlign: TextAlign.center,
                style: TextStyle(color: TerangaTheme.textDim)),
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: list.length,
          itemBuilder: (_, i) {
            final s = list[i];
            return Card(
              color: TerangaTheme.card,
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: Image.network(
                    s.posterUrl,
                    width: 48,
                    height: 64,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) =>
                        const SizedBox(width: 48, height: 64),
                  ),
                ),
                title: Text(s.title),
                subtitle: Text('${s.genre} · ${s.year} · ★ ${s.rating.toStringAsFixed(1)}'),
                onTap: () => Navigator.push(context, MaterialPageRoute(
                    builder: (_) => DetailScreen(seriesId: s.id))),
              ),
            );
          },
        );
      },
    );
  }

  bool _matches(Series s, String token) {
    final hay = [
      _normalize(s.title),
      _normalize(s.genre),
      ...s.cast.map(_normalize),
    ];
    return hay.any((h) => h.contains(token));
  }
}

class _Suggestions extends StatelessWidget {
  const _Suggestions();

  static const suggestions = [
    'Amour à Médina', 'Romance', 'Comédie', 'Thriller', 'Dakar', 'Wolof',
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Suggestions populaires',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: suggestions
                .map((s) => ActionChip(
                      label: Text(s),
                      backgroundColor: TerangaTheme.card,
                      onPressed: () {}, // TODO: préremplir le champ
                    ))
                .toList(),
          ),
        ],
      ),
    );
  }
}
