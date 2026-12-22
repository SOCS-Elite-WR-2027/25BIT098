import 'package:material_ui/material_ui.dart';

import '../core/theme/app_colors.dart';
import '../models/awareness_resource.dart';

IconData resourceTypeIcon(ResourceType type) {
  switch (type) {
    case ResourceType.definition:
      return Icons.menu_book_outlined;
    case ResourceType.right:
      return Icons.verified_user_outlined;
    case ResourceType.responsibility:
      return Icons.task_alt_rounded;
    case ResourceType.guidance:
      return Icons.explore_outlined;
  }
}

Color resourceTypeColor(ResourceType type, {bool dark = false}) =>
    AppColors.categoryColor(type.defaultCategory, dark: dark);

class ResourceTypeChip extends StatelessWidget {
  final ResourceType type;
  final bool compact;

  const ResourceTypeChip({super.key, required this.type, this.compact = false});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final color = resourceTypeColor(type, dark: isDark);

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 10,
        vertical: compact ? 3 : 5,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: isDark ? 0.2 : 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(resourceTypeIcon(type), size: compact ? 12 : 14, color: color),
          const SizedBox(width: 5),
          Text(
            type.label,
            style: TextStyle(
              color: color,
              fontSize: compact ? 11 : 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
