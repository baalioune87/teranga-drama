import 'package:cloud_firestore/cloud_firestore.dart';

/// Modèle Série (drama).
class Series {
  final String id;
  final String title;
  final String synopsis;
  final String genre; // Romance, Comédie, Thriller, Drame...
  final int year;
  final int ageRating; // 12, 16...
  final double rating;
  final String posterUrl;
  final String bannerUrl;
  final List<String> cast;
  final List<String> freeTrialEpisodes; // ex: ["E2","E3","E4","E5"]
  final bool isPremium;
  final bool isTop; // mis en avant sur l'accueil
  final List<String> searchKeywords; // titre/genre/cast normalisés (recherche)

  Series({
    required this.id,
    required this.title,
    required this.synopsis,
    required this.genre,
    required this.year,
    required this.ageRating,
    required this.rating,
    required this.posterUrl,
    required this.bannerUrl,
    required this.cast,
    required this.freeTrialEpisodes,
    required this.isPremium,
    required this.isTop,
    this.searchKeywords = const [],
  });

  factory Series.fromDoc(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return Series(
      id: doc.id,
      title: d['title'] ?? '',
      synopsis: d['synopsis'] ?? '',
      genre: d['genre'] ?? 'Drame',
      year: d['year'] ?? 2026,
      ageRating: d['ageRating'] ?? 16,
      rating: (d['rating'] ?? 4.5).toDouble(),
      posterUrl: d['posterUrl'] ?? '',
      bannerUrl: d['bannerUrl'] ?? '',
      cast: List<String>.from(d['cast'] ?? []),
      freeTrialEpisodes: List<String>.from(d['freeTrialEpisodes'] ?? []),
      isPremium: d['isPremium'] ?? true,
      isTop: d['isTop'] ?? false,
      searchKeywords: List<String>.from(d['searchKeywords'] ?? []),
    );
  }

  Map<String, dynamic> toMap() => {
        'title': title,
        'synopsis': synopsis,
        'genre': genre,
        'year': year,
        'ageRating': ageRating,
        'rating': rating,
        'posterUrl': posterUrl,
        'bannerUrl': bannerUrl,
        'cast': cast,
        'freeTrialEpisodes': freeTrialEpisodes,
        'isPremium': isPremium,
        'isTop': isTop,
        'searchKeywords': searchKeywords,
      };
}

/// Modèle Épisode.
class Episode {
  final String id;
  final String seriesId;
  final int season;
  final int number;
  final String title;
  final int durationMin;
  final String videoUrl;
  final bool isPremium;

  Episode({
    required this.id,
    required this.seriesId,
    required this.season,
    required this.number,
    required this.title,
    required this.durationMin,
    required this.videoUrl,
    required this.isPremium,
  });

  String get label => 'E$number';

  factory Episode.fromDoc(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return Episode(
      id: doc.id,
      seriesId: d['seriesId'] ?? '',
      season: d['season'] ?? 1,
      number: d['number'] ?? 1,
      title: d['title'] ?? '',
      durationMin: d['durationMin'] ?? 26,
      videoUrl: d['videoUrl'] ?? '',
      isPremium: d['isPremium'] ?? true,
    );
  }

  /// Un épisode est offert s'il figure dans la liste d'essai gratuit de la série.
  bool isFreeFor(Series series) =>
      series.freeTrialEpisodes.contains(label) || !isPremium;
}
