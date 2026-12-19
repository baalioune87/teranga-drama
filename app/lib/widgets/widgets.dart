import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../core/theme.dart';
import '../models/models.dart';

/// Bannière héro de l'accueil (série mise en avant).
class HeroBanner extends StatelessWidget {
  const HeroBanner({super.key, required this.series});

  final Series series;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 420,
      child: Stack(
        fit: StackFit.expand,
        children: [
          CachedNetworkImage(imageUrl: series.bannerUrl, fit: BoxFit.cover),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: [0, 0.3, 0.95],
                colors: [
                  Color(0x590D1117),
                  Colors.transparent,
                  Color(0xF2101820),
                ],
              ),
            ),
          ),
          Positioned(
            left: 16,
            right: 16,
            bottom: 20,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: TerangaTheme.yellow,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Text('NOUVEAUTÉ',
                      style: TextStyle(
                          color: Colors.black,
                          fontWeight: FontWeight.bold,
                          fontSize: 11)),
                ),
                const SizedBox(height: 8),
                Text(series.title,
                    style: const TextStyle(
                        fontSize: 26, fontWeight: FontWeight.bold)),
                Text(series.synopsis,
                    style: const TextStyle(color: Color(0xFFC9D4DE))),
                Text(
                  'S01 · ${series.genre} · ${series.year} · ${series.ageRating}+',
                  style: const TextStyle(
                      color: TerangaTheme.textDim, fontSize: 12),
                ),
                const SizedBox(height: 10),
                Row(children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {},
                      icon: const Icon(Icons.play_arrow),
                      label: const Text('Regarder'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {},
                      icon: const Icon(Icons.add),
                      label: const Text('Ma liste'),
                    ),
                  ),
                ]),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Rangée horizontale de vignettes (tendances, classiques...).
class SeriesRow extends StatelessWidget {
  const SeriesRow(
      {super.key, required this.title, required this.seriesList, this.onViewAll});

  final String title;
  final List<Series> seriesList;
  final VoidCallback? onViewAll;

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(title,
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            TextButton(
                onPressed: onViewAll,
                child: const Text('Tout voir ›',
                    style: TextStyle(color: TerangaTheme.yellow))),
          ],
        ),
      ),
      SizedBox(
        height: 200,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: seriesList.length,
          separatorBuilder: (_, __) => const SizedBox(width: 8),
          itemBuilder: (_, i) {
            final s = seriesList[i];
            return GestureDetector(
              onTap: () {}, // -> DetailScreen(seriesId: s.id)
              child: SizedBox(
                width: 110,
                child: Column(crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: CachedNetworkImage(
                          imageUrl: s.posterUrl,
                          height: 150,
                          width: 110,
                          fit: BoxFit.cover,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(s.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 12)),
                      Text('${s.genre} · ★ ${s.rating.toStringAsFixed(1)}',
                          style: const TextStyle(
                              fontSize: 10, color: TerangaTheme.textDim)),
                    ]),
              ),
            );
          },
        ),
      ),
    ]);
  }
}
