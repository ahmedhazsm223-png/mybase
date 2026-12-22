// The ONLY file that imports youtube_player_iframe.
import 'package:flutter/material.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';

/// A YouTube video inside the app, by its id or link.
class AppYoutubePlayer extends StatefulWidget {
  const AppYoutubePlayer({
    super.key,
    required this.video,
    this.autoPlay = false,
  });

  /// "dQw4w9WgXcQ" or a full youtube.com / youtu.be link.
  final String video;
  final bool autoPlay;

  /// The video id from a link, or the text itself.
  static String idOf(String video) {
    final uri = Uri.tryParse(video);
    if (uri == null || uri.host.isEmpty) return video;
    if (uri.host.contains('youtu.be')) return uri.pathSegments.first;
    return uri.queryParameters['v'] ??
        (uri.pathSegments.length > 1 ? uri.pathSegments.last : video);
  }

  @override
  State<AppYoutubePlayer> createState() => _AppYoutubePlayerState();
}

class _AppYoutubePlayerState extends State<AppYoutubePlayer> {
  late final YoutubePlayerController _c = YoutubePlayerController.fromVideoId(
    videoId: AppYoutubePlayer.idOf(widget.video),
    autoPlay: widget.autoPlay,
    params: const YoutubePlayerParams(showFullscreenButton: true),
  );

  @override
  void dispose() {
    _c.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      YoutubePlayer(controller: _c, aspectRatio: 16 / 9);
}
