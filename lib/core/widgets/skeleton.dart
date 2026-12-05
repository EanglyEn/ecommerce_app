import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

import 'package:ecommerce_app/core/theme/theme.dart';

class Skeleton extends StatelessWidget {
  const Skeleton({super.key, required this.child, this.onDark = false});

  static bool animate = true;

  final Widget child;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final dark = onDark || Theme.of(context).brightness == Brightness.dark;
    return Shimmer.fromColors(
      baseColor: onDark
          ? const Color(0xFF26262C)
          : dark
              ? colors.line
              : const Color(0xFFE9E9EE),
      highlightColor: onDark
          ? const Color(0xFF3A3A42)
          : dark
              ? Color.alphaBlend(
                  Colors.white.withValues(alpha: 0.06), colors.surface)
              : const Color(0xFFF7F7F9),
      period: const Duration(milliseconds: 1400),
      enabled: animate,
      child: child,
    );
  }
}

class SkeletonBox extends StatelessWidget {
  const SkeletonBox({
    super.key,
    this.width,
    this.height,
    this.radius = 10,
    this.shape = BoxShape.rectangle,
  });

  final double? width;
  final double? height;
  final double radius;
  final BoxShape shape;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: shape,
        borderRadius:
            shape == BoxShape.circle ? null : BorderRadius.circular(radius),
      ),
    );
  }
}

Widget loadingImageFrame(
  BuildContext context,
  Widget child,
  int? frame,
  bool wasSynchronouslyLoaded,
) =>
    _framed(child, frame, wasSynchronouslyLoaded, onDark: false);

Widget loadingImageFrameOnDark(
  BuildContext context,
  Widget child,
  int? frame,
  bool wasSynchronouslyLoaded,
) =>
    _framed(child, frame, wasSynchronouslyLoaded, onDark: true);

Widget _framed(
  Widget child,
  int? frame,
  bool wasSynchronouslyLoaded, {
  required bool onDark,
}) {
  if (wasSynchronouslyLoaded) return child;
  return Stack(
    fit: StackFit.passthrough,
    children: [
      if (frame == null)
        Positioned.fill(
          child: Skeleton(
            onDark: onDark,
            child: const SkeletonBox(radius: 0),
          ),
        ),
      AnimatedOpacity(
        opacity: frame == null ? 0 : 1,
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOut,
        child: child,
      ),
    ],
  );
}
