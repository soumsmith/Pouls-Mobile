import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';

/// Affiche la miniature de la vidéo (avec un indicateur de chargement)
/// par-dessus le lecteur YouTube tant que la lecture n'a pas réellement
/// démarré, au lieu d'un écran noir. Utilise la même URL de miniature que les
/// cartes de l'accueil : déjà en cache disque, donc affichée instantanément.
class VideoStartupPlaceholder extends StatefulWidget {
  const VideoStartupPlaceholder({
    super.key,
    required this.controller,
    required this.youtubeVideoId,
  });

  final YoutubePlayerController? controller;
  final String youtubeVideoId;

  @override
  State<VideoStartupPlaceholder> createState() => _VideoStartupPlaceholderState();
}

class _VideoStartupPlaceholderState extends State<VideoStartupPlaceholder> {
  bool _hasStarted = false;

  @override
  void initState() {
    super.initState();
    widget.controller?.addListener(_onPlayerChanged);
    _onPlayerChanged();
  }

  @override
  void didUpdateWidget(VideoStartupPlaceholder oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller?.removeListener(_onPlayerChanged);
      widget.controller?.addListener(_onPlayerChanged);
      _hasStarted = false;
      _onPlayerChanged();
    }
  }

  @override
  void dispose() {
    widget.controller?.removeListener(_onPlayerChanged);
    super.dispose();
  }

  void _onPlayerChanged() {
    final controller = widget.controller;
    if (_hasStarted || controller == null) return;
    if (controller.value.isPlaying) {
      if (mounted) setState(() => _hasStarted = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.controller == null || widget.youtubeVideoId.isEmpty) {
      return const SizedBox.shrink();
    }
    return IgnorePointer(
      child: AnimatedOpacity(
        opacity: _hasStarted ? 0 : 1,
        duration: const Duration(milliseconds: 250),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Container(color: Colors.black),
            CachedNetworkImage(
              imageUrl: 'https://img.youtube.com/vi/${widget.youtubeVideoId}/mqdefault.jpg',
              fit: BoxFit.contain,
              errorWidget: (_, _, _) => const SizedBox.shrink(),
            ),
            const Center(
              child: SizedBox(
                width: 36,
                height: 36,
                child: CircularProgressIndicator(
                  strokeWidth: 3,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
