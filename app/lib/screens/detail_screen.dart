import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../core/theme.dart';
import '../models/models.dart';
import '../services/catalog_service.dart';
import 'player_screen.dart';
import 'subscription_screen.dart';

/// Écran ④ Détail de la série : synopsis, distribution,
/// épisodes d'essai gratuit E2-E5, bouton lecteur.
class DetailScreen extends StatefulWidget {
  const DetailScreen({super.key, required this.seriesId});

  final String seriesId;

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  final _catalog = CatalogService();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Series>(
      future: _catalog.getSeries(widget.seriesId),
      builder: (context, snap) {
        if (!snap.hasData) {
          return const Scaffold(
              body: Center(child: CircularProgressIndicator()));
        }
        final s = snap.data!;
        return Scaffold(
          body: CustomScrollView(slivers: [
            SliverAppBar(
              expandedHeight: 340,
              pinned: true,
              flexibleSpace: FlexibleSpaceBar(
                background: Stack(fit: StackFit.expand, children: [
                  CachedNetworkImage(
                      imageUrl: s.bannerUrl, fit: BoxFit.cover),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Colors.transparent, Color(0xF2101820)]),
                    ),
                  ),
                  Positioned(
                    left: 16, bottom: 12,
                    child: Wrap(spacing: 6, children: [
                      _pill('★ ${s.rating.toStringAsFixed(1)}'),
                      _pill('${s.year}'),
                      _pill('${s.ageRating}+'),
                    ]),
                  ),
                ]),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(s.title,
                        style: const TextStyle(
                            fontSize: 24, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    ElevatedButton.icon(
                      onPressed: () => Navigator.push(context,
                          MaterialPageRoute(
                              builder: (_) => PlayerScreen(seriesId: s.id))),
                      icon: const Icon(Icons.play_arrow),
                      label: const Text('S1 E1 — Essai gratuit'),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFF16A34A).withOpacity(0.12),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: TerangaTheme.green,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: const Text('ESSAI GRATUIT',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold)),
                        ),
                        const SizedBox(width: 8),
                        const Expanded(
                          child: Text(
                              'Épisodes offerts : E2 · E3 · E4 · E5 — la suite dès l\'abonnement.',
                              style: TextStyle(fontSize: 12)),
                        ),
                      ]),
                    ),
                    const SizedBox(height: 16),
                    const Text('Synopsis',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 6),
                    Text(s.synopsis,
                        style: const TextStyle(
                            color: TerangaTheme.textDim, height: 1.5)),
                    const SizedBox(height: 16),
                    const Text('Distribution',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 12,
                      children: s.cast
                          .map((name) => Column(children: [
                                CircleAvatar(
                                  radius: 24,
                                  backgroundColor: TerangaTheme.yellow,
                                  child: Text(name[0],
                                      style: const TextStyle(
                                          color: Colors.black,
                                          fontWeight: FontWeight.bold)),
                                ),
                                const SizedBox(height: 4),
                                Text(name,
                                    style: const TextStyle(
                                        fontSize: 11,
                                        color: TerangaTheme.textDim)),
                              ]))
                          .toList(),
                    ),
                    const SizedBox(height: 24),
                    OutlinedButton(
                      onPressed: () => Navigator.push(context,
                          MaterialPageRoute(
                              builder: (_) => const SubscriptionScreen())),
                      child: const Text(
                          'Voir les forfaits — dès 500 FCFA'),
                    ),
                  ],
                ),
              ),
            ),
          ]),
        );
      },
    );
  }

  Widget _pill(String text) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          border: Border.all(color: TerangaTheme.yellow),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(text,
            style: const TextStyle(
                color: TerangaTheme.yellow, fontSize: 11)),
      );
}
