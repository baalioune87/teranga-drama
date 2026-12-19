import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../core/theme.dart';
import '../models/models.dart';
import '../services/catalog_service.dart';
import '../widgets/widgets.dart';
import 'catalog_screen.dart';
import 'profile_screen.dart';
import 'search_screen.dart';

/// Écran ① Accueil : héro + tendances + continuer à regarder,
/// avec barre de navigation (Catalogue, Recherche, Profil).
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _catalog = CatalogService();
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      _homeBody(),
      const CatalogScreen(),
      const SearchScreen(),
      const ProfileScreen(),
    ];
    return Scaffold(
      appBar: AppBar(
        title: const Text('TERANGA DRAMA 🇸🇳',
            style: TextStyle(color: TerangaTheme.yellow)),
        actions: [
          IconButton(onPressed: () {}, icon: const Icon(Icons.account_circle)),
        ],
      ),
      body: pages[_tab],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _tab,
        onTap: (i) => setState(() => _tab = i),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Accueil'),
          BottomNavigationBarItem(
              icon: Icon(Icons.grid_view), label: 'Catalogue'),
          BottomNavigationBarItem(icon: Icon(Icons.search), label: 'Recherche'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Mon profil'),
        ],
      ),
    );
  }

  Widget _homeBody() {
    return StreamBuilder<QuerySnapshot>(
      stream: _catalog.topSeries(),
      builder: (context, snap) {
        if (!snap.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final all = snap.data!.docs;
        if (all.isEmpty) {
          return const Center(child: Text('Catalogue bientôt disponible'));
        }
        final hero = Series.fromDoc(all.first); // TODO: trier par date
        final rest = all.skip(1).map(Series.fromDoc).toList();
        return ListView(
          children: [
            HeroBanner(series: hero),
            const SeriesRow(title: 'Tendances au Sénégal', seriesList: []),
            SeriesRow(title: 'Nouveautés', seriesList: rest),
          ],
        );
      },
    );
  }
}
