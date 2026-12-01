import 'package:flutter/material.dart';

/// Imagen PNG del skin con fallback automático si el archivo no existe.
class SkinImage extends StatelessWidget {
  const SkinImage({
    super.key,
    required this.assetPath,
    this.fallback,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
    this.alignment = Alignment.center,
  });

  final String assetPath;
  final Widget? fallback;
  final BoxFit fit;
  final double? width;
  final double? height;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      assetPath,
      fit: fit,
      width: width,
      height: height,
      alignment: alignment,
      errorBuilder: (_, __, ___) => fallback ?? const SizedBox.shrink(),
    );
  }
}

/// Contenedor con PNG de fondo estirado y contenido encima.
/// [fallback] debe ser solo decoración (sin hijos); el [child] se pinta una vez encima.
class SkinPanel extends StatelessWidget {
  const SkinPanel({
    super.key,
    required this.assetPath,
    required this.child,
    this.padding = EdgeInsets.zero,
    this.fallback,
    this.borderRadius,
  });

  final String assetPath;
  final Widget child;
  final EdgeInsets padding;
  final Widget? fallback;
  final BorderRadius? borderRadius;

  @override
  Widget build(BuildContext context) {
    final clip = borderRadius != null
        ? ClipRRect(borderRadius: borderRadius!, child: _buildStack())
        : _buildStack();
    return clip;
  }

  Widget _buildStack() {
    return Stack(
      fit: StackFit.passthrough,
      children: [
        Positioned.fill(
          child: SkinImage(
            assetPath: assetPath,
            fit: BoxFit.fill,
            fallback: fallback,
          ),
        ),
        Padding(padding: padding, child: child),
      ],
    );
  }
}
