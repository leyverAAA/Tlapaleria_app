import 'package:material_ui/material_ui.dart';

import '/core/theme/app_theme.dart';
import '/core/utils/category_visual.dart';

/// Círculo de categoría uniforme: círculo blanco con sombra suave e imagen o ícono limpio.
class CategoryCircle extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const CategoryCircle({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isAll = label == 'Todos';
    final visual = CategoryVisual.of(label);
    final icon = isAll ? Icons.apps_rounded : visual.icon;
    final imagePath = isAll ? null : visual.imagePath;

    return Semantics(
      button: true,
      selected: selected,
      label: 'Categoría $label',
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                curve: Curves.easeOut,
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white,
                  border: Border.all(
                    color: selected
                        ? AppColors.primaryOrange
                        : AppColors.border,
                    width: selected ? 2.2 : 1,
                  ),
                  boxShadow: AppShadows.softCircle,
                ),
                child: ClipOval(
                  child: imagePath != null
                      ? Padding(
                          padding: const EdgeInsets.all(8),
                          child: Image.asset(
                            imagePath,
                            fit: BoxFit.contain,
                            excludeFromSemantics: true,
                            errorBuilder: (context, error, stackTrace) => Icon(
                              icon,
                              size: 24,
                              color: selected
                                  ? AppColors.primaryOrange
                                  : AppColors.ink,
                            ),
                          ),
                        )
                      : Icon(
                          icon,
                          size: 25,
                          color: selected
                              ? AppColors.primaryOrange
                              : AppColors.ink,
                        ),
                ),
              ),
              const SizedBox(height: 7),
              SizedBox(
                width: 84,
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: AppTheme.bodyFont,
                    fontSize: 11.5,
                    height: 1.2,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    color: selected
                        ? AppColors.primaryOrange
                        : AppColors.inkMuted,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
