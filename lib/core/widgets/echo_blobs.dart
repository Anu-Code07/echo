import 'package:flutter/material.dart';

/// Soft decorative circles used as background texture across Echo screens.
class EchoBlobField extends StatelessWidget {
  const EchoBlobField({
    super.key,
    required this.blobs,
    this.child,
  });

  final List<EchoBlobSpec> blobs;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      clipBehavior: Clip.none,
      children: [
        ...blobs.map((b) => Positioned(
              top: b.top,
              left: b.left,
              right: b.right,
              bottom: b.bottom,
              child: EchoBlob(color: b.color, size: b.size, blur: b.blur),
            )),
        if (child != null) child!,
      ],
    );
  }
}

class EchoBlobSpec {
  const EchoBlobSpec({
    required this.color,
    required this.size,
    this.top,
    this.left,
    this.right,
    this.bottom,
    this.blur = 0,
  });

  final Color color;
  final double size;
  final double? top;
  final double? left;
  final double? right;
  final double? bottom;
  final double blur;
}

class EchoBlob extends StatelessWidget {
  const EchoBlob({
    super.key,
    required this.color,
    required this.size,
    this.blur = 0,
  });

  final Color color;
  final double size;
  final double blur;

  @override
  Widget build(BuildContext context) {
    final blob = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color),
    );
    if (blur <= 0) return blob;
    return ImageFiltered(
      imageFilter: ColorFilter.mode(Colors.transparent, BlendMode.dst),
      child: blob,
    );
  }
}

/// Corner blob accent inside cards.
class EchoCardBlobAccent extends StatelessWidget {
  const EchoCardBlobAccent({super.key, required this.color, this.size = 80, this.alignment = Alignment.topRight});

  final Color color;
  final double size;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: alignment,
      child: OverflowBox(
        maxWidth: size * 1.4,
        maxHeight: size * 1.4,
        child: EchoBlob(color: color, size: size),
      ),
    );
  }
}
