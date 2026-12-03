import 'package:material_ui/material_ui.dart';

import '/core/theme/app_theme.dart';

/// Logotipo de marca en versión blanca (sobre naranja) o estándar (sobre claro).
class BrandLogo extends StatelessWidget {
  final double height;
  final bool withBorder;
  final bool whiteOnOrange;

  const BrandLogo({
    super.key,
    this.height = 36,
    this.withBorder = false,
    this.whiteOnOrange = false,
  });

  @override
  Widget build(BuildContext context) {
    final logoImage = SizedBox(
      width: height * 1.82,
      height: height,
      child: Image.asset(
        'assets/images/Logo.png',
        fit: BoxFit.contain,
        semanticLabel: 'Logotipo de Tlapalería App',
      ),
    );

    if (whiteOnOrange) {
      return ColorFiltered(
        colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn),
        child: logoImage,
      );
    }

    return Container(
      padding: EdgeInsets.symmetric(horizontal: height * 0.18, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: withBorder ? Border.all(color: AppColors.border) : null,
      ),
      child: logoImage,
    );
  }
}

/// Encabezado de marca naranja sólido con logotipo blanco centrado.
class BrandHeader extends StatelessWidget {
  final String eyebrow;
  final String title;
  final Widget? trailing;
  final Widget? child;
  final bool showLogo;
  final EdgeInsetsGeometry padding;

  const BrandHeader({
    super.key,
    required this.eyebrow,
    required this.title,
    this.trailing,
    this.child,
    this.showLogo = true,
    this.padding = const EdgeInsets.fromLTRB(20, 8, 20, 14),
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(
        bottom: Radius.circular(AppRadius.hero),
      ),
      child: ColoredBox(
        color: AppColors.primaryOrange,
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: padding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (showLogo)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const SizedBox(width: 48),
                      const Expanded(
                        child: Center(
                          child: BrandLogo(height: 38, whiteOnOrange: true),
                        ),
                      ),
                      SizedBox(
                        width: 48,
                        child: trailing ?? const SizedBox.shrink(),
                      ),
                    ],
                  )
                else if (trailing != null)
                  Align(alignment: Alignment.centerRight, child: trailing!),
                const SizedBox(height: 4),
                Text(
                  title,
                  textAlign: showLogo ? TextAlign.center : TextAlign.start,
                  style: const TextStyle(
                    fontFamily: AppTheme.displayFont,
                    fontSize: 21,
                    height: 1.1,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.3,
                    color: Colors.white,
                  ),
                ),
                if (child != null) ...[const SizedBox(height: 12), child!],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
