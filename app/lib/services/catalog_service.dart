import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/models.dart';

/// Accès au catalogue Firestore.
/// Collection : series/{id} et sous-collection episodes/{id}.
class CatalogService {
  final _db = FirebaseFirestore.instance;

  Stream<List<Series>> topSeries() => _db
      .collection('series')
      .where('isTop', isEqualTo: true)
      .limit(10)
      .snapshots()
      .map((s) => s.docs.map(Series.fromDoc).toList());

  Stream<List<Series>> byGenre(String? genre) {
    Query<Map<String, dynamic>> q = _db.collection('series');
    if (genre != null) q = q.where('genre', isEqualTo: genre);
    return q.snapshots().map((s) => s.docs.map(Series.fromDoc).toList());
  }

  /// Recherche par mots-clés normalisés (champ `searchKeywords` sur chaque
  /// série : titre, genre et cast normalisés, un mot par entrée).
  Stream<QuerySnapshot> searchByTokens(List<String> tokens) => _db
      .collection('series')
      .where('searchKeywords', arrayContains: tokens.first)
      .limit(30)
      .snapshots();

  Future<Series> getSeries(String id) async =>
      Series.fromDoc(await _db.collection('series').doc(id).get());

  Future<List<Episode>> episodes(String seriesId, {int season = 1}) async {
    final snap = await _db
        .collection('series')
        .doc(seriesId)
        .collection('episodes')
        .where('season', isEqualTo: season)
        .orderBy('number')
        .get();
    return snap.docs.map(Episode.fromDoc).toList();
  }
}
