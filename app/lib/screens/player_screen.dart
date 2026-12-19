import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:chewie/chewie.dart';
import '../core/theme.dart';
import '../models/models.dart';
import '../services/catalog_service.dart';
import '../services/watch_progress_service.dart';
import 'subscription_screen.dart';

/// Écran ③ Lecteur vidéo : lecture, sous-titres, épisodes,
/// épisodes premium verrouillés → renvoi vers l'abonnement.
class PlayerScreen extends StatefulWidget {
  const PlayerScreen({super.key, required this.seriesId, this.season = 1});

  final String seriesId;
  final int season;

  @override
  State<PlayerScreen> createState() => _PlayerScreenState();
}

class _PlayerScreenState extends State<PlayerScreen> {
  final _catalog = CatalogService();
  final _progress = WatchProgressService();

  VideoPlayerController? _videoCtrl;
  ChewieController? _chewie;
  Series? _series;
  List<Episode> _episodes = [];
  Episode? _current;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final s = await _catalog.getSeries(widget.seriesId);
    final eps = await _catalog.episodes(widget.seriesId, season: widget.season);
    setState(() { _series = s; _episodes = eps; });
    if (eps.isNotEmpty) await _play(eps.first);
  }

  Future<void> _play(Episode ep) async {
    // TODO: brancher le contrôle d'accès serveur réel :
    // si ep est premium et l'utilisateur non abonné -> SubscriptionScreen.
    final old = _videoCtrl;
    final ctrl = VideoPlayerController.networkUrl(Uri.parse(ep.videoUrl));
    await old?.dispose();
    await ctrl.initialize();
    final pos = await _progress.get(ep);
    if (pos > 0 && pos < ctrl.value.duration.inSeconds) {
      await ctrl.seekTo(Duration(seconds: pos));
    }
    _chewie = ChewieController(
      videoPlayerController: ctrl,
      autoPlay: true,
      looping: false,
      subtitleBuilders: const DefaultSubtitlesBuilder(),
    );
    setState(() { _videoCtrl = ctrl; _current = ep; });
  }

  @override
  void dispose() {
    _videoCtrl?.dispose();
    _chewie?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final series = _series;
    return Scaffold(
      backgroundColor: TerangaTheme.surface,
      body: series == null
          ? const Center(child: CircularProgressIndicator())
          : Column(children: [
              AspectRatio(
                aspectRatio: 16 / 9,
                child: _chewie != null
                    ? Chewie(controller: _chewie!)
                    : const ColoredBox(
                        color: Colors.black,
                        child: Center(child: CircularProgressIndicator())),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (_current != null) ...[
                      Text(
                          '${series.title} — S${_current!.season} ${_current!.label} : ${_current!.title}',
                          style: const TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      const Text(
                          'Audio : Wolof · Sous-titres : Français, English · Qualité auto (HD)',
                          style: TextStyle(
                              fontSize: 12, color: TerangaTheme.textDim)),
                    ],
                  ]),
              ),
              const Divider(color: Color(0xFF1B2633)),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: _episodes.length,
                  itemBuilder: (_, i) {
                    final ep = _episodes[i];
                    final isCurrent = _current?.id == ep.id;
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Container(
                        width: 56,
                        height: 40,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: const Color(0xFF14532D),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(ep.label,
                            style: const TextStyle(color: Color(0xFFA7F3D0))),
                      ),
                      title: Text(ep.title,
                          style: TextStyle(
                              fontWeight: isCurrent
                                  ? FontWeight.bold : FontWeight.normal)),
                      subtitle: Text('${ep.durationMin} min'),
                      trailing: ep.isPremium
                          ? IconButton(
                              icon: const Icon(Icons.lock,
                                  color: TerangaTheme.red),
                              onPressed: () => Navigator.push(context,
                                  MaterialPageRoute(builder: (_) =>
                                      const SubscriptionScreen())),
                            )
                          : IconButton(
                              icon: Icon(isCurrent
                                  ? Icons.pause_circle
                                  : Icons.play_circle,
                                  color: TerangaTheme.yellow),
                              onPressed: () => _play(ep),
                            ),
                    );
                  },
                ),
              ),
            ]),
    );
  }
}
