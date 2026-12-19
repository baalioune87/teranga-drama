import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../core/theme.dart';
import '../models/models.dart';
import '../services/catalog_service.dart';
import 'detail_screen.dart';

/// Écran ② Catalogue : filtres par genre + grille de séries.
class CatalogScreen extends StatefulWidget {
  const CatalogScreen({super.key});

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  final _catalog = CatalogService();
  String? _genre;

  static const genres = ['Romance', 'Comédie', 'Thriller', 'Drame'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Catalogue')),
      body: Column(children: [
        SizedBox(
          height: 44,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: [
              _chip('Tout', null),
              ...genres.map(_chip),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 8),
                child: Center(child: Text('Wolof VOST',
                    style: TextStyle(color: TerangaTheme.textDim))),
              ),
            ],
          ),
        ),
        Expanded(
          child: StreamBuilder<QuerySnapshot>(
            stream: _catalog.byGenre(_genre),
            builder: (context, snap) {
              if (!snap.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              final list = snap.data!.docs.map(Series.fromDoc).toList();
              return GridView.builder(
                padding: const EdgeInsets.all(16),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3, childAspectRatio: 0.62),
                itemCount: list.length,
                itemBuilder: (_, i) {
                  final s = list[i];
                  return GestureDetector(
                    onTap: () => Navigator.push(context, MaterialPageRoute(
                        builder: (_) => DetailScreen(seriesId: s.id))),
                    child: Column(children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: CachedNetworkImage(
                              imageUrl: s.posterUrl, fit: BoxFit.cover,
                              width: double.infinity),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(s.title, maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 12)),
                      Text('${s.genre} · ${s.year} · ★ ${s.rating.toStringAsFixed(1)}',
                          style: const TextStyle(
                              fontSize: 10, color: TerangaTheme.textDim)),
                    ]),
                  );
                },
              );
            },
          ),
        ),
      ]),
    );
  }

  Widget _chip(String label, String? genre) => Padding(
        padding: const EdgeInsets.only(right: 8),
        child: ChoiceChip(
          label: Text(label),
          selected: _genre == genre,
          onSelected: (_) => setState(() => _genre = genre),
        ),
      );
}
