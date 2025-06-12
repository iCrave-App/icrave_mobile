import 'package:flutter/material.dart';

class RoundedUnderlineTabIndicator extends Decoration {
  final EdgeInsetsGeometry padding;
  final Color color;
  final BorderRadius borderRadius;

  const RoundedUnderlineTabIndicator({
    required this.color,
    this.padding = EdgeInsets.zero,
    this.borderRadius = BorderRadius.zero,
  });

  @override
  BoxPainter createBoxPainter([VoidCallback? onChanged]) {
    return _RoundedUnderlinePainter(this, onChanged);
  }
}

class _RoundedUnderlinePainter extends BoxPainter {
  final RoundedUnderlineTabIndicator decoration;

  _RoundedUnderlinePainter(this.decoration, VoidCallback? onChanged)
      : super(onChanged);

  @override
  void paint(Canvas canvas, Offset offset, ImageConfiguration config) {
    final Rect labelRect = Offset(
      offset.dx + (config.size?.width ?? 0) / 2 - config.size!.width / 2,
      offset.dy + (config.size?.height ?? 0) / 2 - config.size!.height / 2,
    ) &
        Size(config.size!.width, config.size!.height);

    final EdgeInsets resolvedPadding =
        decoration.padding.resolve(TextDirection.ltr);

    final Rect paddedRect = resolvedPadding.inflateRect(labelRect);

    final RRect rRect = RRect.fromRectAndRadius(
      paddedRect,
      decoration.borderRadius.topLeft,
    );

    final Paint paint = Paint()
      ..color = decoration.color
      ..style = PaintingStyle.fill;

    canvas.drawRRect(rRect, paint);
  }
}
