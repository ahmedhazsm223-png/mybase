// The ONLY file that imports cached_network_image.
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

/// An image from the internet, saved on the phone after the first load.
class AppNetworkImage extends StatelessWidget {
  const AppNetworkImage(
    this.url, {
    super.key,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.radius = 0,
  });

  final String url;
  final double? width;
  final double? height;
  final BoxFit fit;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: CachedNetworkImage(
        imageUrl: url,
        width: width,
        height: height,
        fit: fit,
        placeholder:
            (_, __) => ColoredBox(color: scheme.surfaceContainerHighest),
        errorWidget:
            (_, __, ___) => ColoredBox(
              color: scheme.surfaceContainerHighest,
              child: Icon(Icons.broken_image_outlined, color: scheme.outline),
            ),
      ),
    );
  }
}
