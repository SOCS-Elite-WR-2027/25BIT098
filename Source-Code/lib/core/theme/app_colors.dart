import 'package:material_ui/material_ui.dartui.dart';

import '../../models/tracker_record.dart';

class AppColors {
  AppColors._();

  // Brand seed (calm, trustworthy deep teal)
  static const Color seed = Color(0xFF0F766E);
  static const Color primaryLight = Color(0xFF0F766E);
  static const Color primaryDark = Color(0xFF5EEAD4);

  // Semantic status colors
  static const Color notStarted = Color(0xFF64748B);
  static const Color inProgress = Color(0xFF2563EB);
  static const Color needsReview = Color(0xFFD97706);
  static const Color completed = Color(0xFF059669);

  // Priority colors
  static const Color priorityLow = Color(0xFF64748B);
  static const Color priorityMedium = Color(0xFFD97706);
  static const Color priorityHigh = Color(0xFFDC2626);

  // Category accent colors
  static const Color catDefinition = Color(0xFF0E7490);
  static const Color catRights = Color(0xFF7C3AED);
  static const Color catResponsibility = Color(0xFF0F766E);
  static const Color catGuidance = Color(0xFF2563EB);
  static const Color catGeneral = Color(0xFF475569);

  static Color statusColor(RecordStatus status, {bool dark = false}) {
    switch (status) {
      case RecordStatus.notStarted:
        return dark ? const Color(0xFF94A3B8) : notStarted;
      case RecordStatus.inProgress:
        return dark ? const Color(0xFF60A5FA) : inProgress;
      case RecordStatus.needsReview:
        return dark ? const Color(0xFFFBBF24) : needsReview;
      case RecordStatus.completed:
        return dark ? const Color(0xFF34D399) : completed;
    }
  }

  static Color statusContainerColor(RecordStatus status, {bool dark = false}) {
    final base = statusColor(status, dark: dark);
    return base.withValues(alpha: dark ? 0.2 : 0.12);
  }

  static Color priorityColor(RecordPriority priority, {bool dark = false}) {
    switch (priority) {
      case RecordPriority.low:
        return dark ? const Color(0xFF94A3B8) : priorityLow;
      case RecordPriority.medium:
        return dark ? const Color(0xFFFBBF24) : priorityMedium;
      case RecordPriority.high:
        return dark ? const Color(0xFFF87171) : priorityHigh;
    }
  }

  static Color categoryColor(RecordCategory category, {bool dark = false}) {
    switch (category) {
      case RecordCategory.definition:
        return dark ? const Color(0xFF22D3EE) : catDefinition;
      case RecordCategory.rights:
        return dark ? const Color(0xFFA78BFA) : catRights;
      case RecordCategory.responsibility:
        return dark ? const Color(0xFF2DD4BF) : catResponsibility;
      case RecordCategory.guidance:
        return dark ? const Color(0xFF60A5FA) : catGuidance;
      case RecordCategory.general:
        return dark ? const Color(0xFF94A3B8) : catGeneral;
    }
  }
}
