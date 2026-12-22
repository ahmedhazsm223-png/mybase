// The ONLY file that imports video_player.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

/// Where a video comes from.
sealed class VideoSource {
  const VideoSource();
  const factory VideoSource.network(String url) = _Network;
  const factory VideoSource.file(String path) = _File;
  const factory VideoSource.asset(String name) = _Asset;
}

class _Network extends VideoSource {
  const _Network(this.url);
  final String url;
}

class _File extends VideoSource {
  const _File(this.path);
  final String path;
}

class _Asset extends VideoSource {
  const _Asset(this.name);
  final String name;
}

/// A video with tap-to-play/pause and a progress bar.
class AppVideoPlayer extends StatefulWidget {
  const AppVideoPlayer({
    super.key,
    required this.source,
    this.autoPlay = false,
    this.loop = false,
  });

  final VideoSource source;
  final bool autoPlay;
  final bool loop;

  @override
  State<AppVideoPlayer> createState() => _AppVideoPlayerState();
}

class _AppVideoPlayerState extends State<AppVideoPlayer> {
  late final VideoPlayerController _c = switch (widget.source) {
    _Network(:final url) => VideoPlayerController.networkUrl(Uri.parse(url)),
    _File(:final path) => VideoPlayerController.file(File(path)),
    _Asset(:final name) => VideoPlayerController.asset(name),
  };
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _c.setLooping(widget.loop);
    _c
        .initialize()
        .then((_) {
          if (!mounted) return;
          setState(() {});
          if (widget.autoPlay) _c.play();
        })
        .catchError((Object _) {
          if (mounted) setState(() => _failed = true);
        });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_failed) {
      return const AspectRatio(
        aspectRatio: 16 / 9,
        child: Center(child: Icon(Icons.error_outline)),
      );
    }
    if (!_c.value.isInitialized) {
      return const AspectRatio(
        aspectRatio: 16 / 9,
        child: Center(child: CircularProgressIndicator()),
      );
    }
    return AspectRatio(
      aspectRatio: _c.value.aspectRatio,
      child: GestureDetector(
        onTap:
            () => setState(() => _c.value.isPlaying ? _c.pause() : _c.play()),
        child: Stack(
          alignment: Alignment.center,
          children: [
            VideoPlayer(_c),
            ValueListenableBuilder(
              valueListenable: _c,
              builder:
                  (_, v, __) => AnimatedOpacity(
                    opacity: v.isPlaying ? 0 : 1,
                    duration: const Duration(milliseconds: 200),
                    child: const CircleAvatar(
                      radius: 28,
                      backgroundColor: Colors.black45,
                      child: Icon(
                        Icons.play_arrow,
                        color: Colors.white,
                        size: 32,
                      ),
                    ),
                  ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: VideoProgressIndicator(_c, allowScrubbing: true),
            ),
          ],
        ),
      ),
    );
  }
}
