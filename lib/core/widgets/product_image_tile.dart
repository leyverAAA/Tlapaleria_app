import 'package:material_ui/material_ui.dart';

import '/core/theme/app_theme.dart';
import '/core/utils/category_visual.dart';

/// Renderiza la imagen real de un producto (asset local o URL de Firebase Storage)
/// siguiendo la lógica de `PlantImage` en Vivero+, con respaldo visual limpio.
class ProductImageTile extends StatelessWidget {
  final String imagePath;
  final String category;
  final double iconSize;
  final BorderRadius borderRadius;
  final BoxFit fit;

  const ProductImageTile({
    super.key,
    this.imagePath = '',
    required this.category,
    this.iconSize = 48,
    this.borderRadius = AppRadius.lgAll,
    this.fit = BoxFit.contain,
  });

  bool get _isUrl =>
      imagePath.startsWith('http://') || imagePath.startsWith('https://');

  Widget _placeholder(CategoryVisual visual) {
    return ColoredBox(
      color: AppColors.surface,
      child: Center(
        child: Icon(
          visual.icon,
          size: iconSize,
          color: AppColors.primaryOrange,
        ),
      ),
    );
  }

  Widget _loading() {
    return const ColoredBox(
      color: AppColors.surface,
      child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final visual = CategoryVisual.of(category);
    final path = imagePath.trim();

    return ClipRRect(
      borderRadius: borderRadius,
      child: ColoredBox(
        color: AppColors.surface,
        child: path.isEmpty
            ? _placeholder(visual)
            : _isUrl
            ? Image.network(
                path,
                fit: fit,
                excludeFromSemantics: true,
                loadingBuilder: (context, child, progress) =>
                    progress == null ? child : _loading(),
                errorBuilder: (context, error, stackTrace) =>
                    _placeholder(visual),
              )
            : Image.asset(
                path,
                fit: fit,
                excludeFromSemantics: true,
                errorBuilder: (context, error, stackTrace) =>
                    _placeholder(visual),
              ),
      ),
    );
  }
}
