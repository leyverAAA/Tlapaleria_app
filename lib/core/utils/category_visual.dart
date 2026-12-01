import 'package:material_ui/material_ui.dart';

import '/core/theme/app_theme.dart';

/// Lenguaje visual por categoría: ícono, imagen representativa y acento uniforme.
class CategoryVisual {
  final IconData icon;
  final String? imagePath;
  final Color accent;

  const CategoryVisual({
    required this.icon,
    this.imagePath,
    this.accent = AppColors.primaryOrange,
  });

  static CategoryVisual of(String category) {
    switch (category.trim().toLowerCase()) {
      case 'herramientas':
        return const CategoryVisual(
          icon: Icons.handyman_outlined,
          imagePath: 'assets/images/products/martillo.png',
        );
      case 'pinturas':
        return const CategoryVisual(
          icon: Icons.format_paint_outlined,
          imagePath: 'assets/images/products/pintura.png',
        );
      case 'fijación':
      case 'fijacion':
      case 'ferretería':
      case 'ferreteria':
        return const CategoryVisual(
          icon: Icons.build_outlined,
          imagePath: 'assets/images/products/tornillos.png',
        );
      case 'medición':
      case 'medicion':
        return const CategoryVisual(
          icon: Icons.straighten_rounded,
          imagePath: 'assets/images/products/cinta_metrica.png',
        );
      case 'protección':
      case 'proteccion':
        return const CategoryVisual(
          icon: Icons.health_and_safety_outlined,
          imagePath: 'assets/images/products/guantes.png',
        );
      case 'construcción':
      case 'construccion':
        return const CategoryVisual(
          icon: Icons.engineering_outlined,
          imagePath: 'assets/images/products/casco.png',
        );
      default:
        return const CategoryVisual(icon: Icons.inventory_2_outlined);
    }
  }
}
