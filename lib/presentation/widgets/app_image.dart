import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// Thin wrapper around CachedNetworkImage with consistent placeholders.
class AppImage extends StatelessWidget {
  final String url;
  final double? width;
  final double? height;
  final BoxFit fit;

  const AppImage({
    super.key,
    required this.url,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
  });

  @override
  Widget build(BuildContext context) {
    return CachedNetworkImage(
      imageUrl: url,
      width: width,
      height: height,
      fit: fit,
      placeholder: (_, __) => Container(color: AppColors.cloud),
      errorWidget: (_, __, ___) => Container(
        color: AppColors.cloud,
        alignment: Alignment.center,
        child: const Icon(Icons.fastfood_rounded, color: AppColors.slate),
      ),
    );
  }
}
