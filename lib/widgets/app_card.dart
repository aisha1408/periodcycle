import 'package:flutter/material.dart';
import 'package:mad/utils/app_themes.dart';

/// A reusable card widget with rounded corners and custom styling
class AppCard extends StatelessWidget {
  final Widget child;
  final double? padding;
  final Color? backgroundColor;
  final double? elevation;
  final VoidCallback? onTap;
  final EdgeInsets? margin;

  const AppCard({
    super.key,
    required this.child,
    this.padding = 16.0,
    this.backgroundColor,
    this.elevation = 2.0,
    this.onTap,
    this.margin,
  });

  @override
  Widget build(BuildContext context) {
    final card = Card(
      elevation: elevation ?? 0,
      color: backgroundColor ?? Theme.of(context).cardColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: EdgeInsets.all(padding ?? 16.0),
        child: child,
      ),
    );

    if (onTap != null) {
      return GestureDetector(onTap: onTap, child: card);
    }

    return card;
  }
}

/// Displays cycle status with phase info
class CycleStatusCard extends StatelessWidget {
  final int cycleDay;
  final String phaseType;
  final String phaseEmoji;
  final bool isFertile;
  final bool isOvulation;

  const CycleStatusCard({
    super.key,
    required this.cycleDay,
    required this.phaseType,
    required this.phaseEmoji,
    this.isFertile = false,
    this.isOvulation = false,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      backgroundColor: isOvulation
          ? AppColors.ovulationYellow.withOpacity(0.1)
          : isFertile
              ? AppColors.fertileOrange.withOpacity(0.1)
              : AppColors.softPink.withOpacity(0.1),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                phaseEmoji,
                style: const TextStyle(fontSize: 40),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Cycle Day $cycleDay',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    Text(
                      phaseType,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (isOvulation) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 8,
                vertical: 4,
              ),
              decoration: BoxDecoration(
                color: AppColors.ovulationYellow,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text(
                '🎯 Ovulation Day',
                style: TextStyle(
                  color: AppColors.darkGray,
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                ),
              ),
            ),
          ] else if (isFertile) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 8,
                vertical: 4,
              ),
              decoration: BoxDecoration(
                color: AppColors.fertileOrange,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text(
                '💚 Fertile Window',
                style: TextStyle(
                  color: AppColors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Calendar day cell for the calendar view
class CalendarDayCell extends StatelessWidget {
  final int? day;
  final bool isToday;
  final bool isPeriod;
  final bool isFertile;
  final bool isOvulation;
  final VoidCallback? onTap;

  const CalendarDayCell({
    super.key,
    this.day,
    this.isToday = false,
    this.isPeriod = false,
    this.isFertile = false,
    this.isOvulation = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    Color backgroundColor = Colors.transparent;
    Color textColor = Theme.of(context).textTheme.bodyLarge?.color ?? Colors.black;

    if (isPeriod) {
      backgroundColor = AppColors.periodRed.withOpacity(0.3);
      textColor = AppColors.periodRed;
    } else if (isOvulation) {
      backgroundColor = AppColors.ovulationYellow.withOpacity(0.3);
      textColor = AppColors.darkGray;
    } else if (isFertile) {
      backgroundColor = AppColors.fertileOrange.withOpacity(0.2);
      textColor = AppColors.darkGray;
    } else if (isToday) {
      backgroundColor = AppColors.softPink.withOpacity(0.3);
    }

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: backgroundColor,
          border: isToday ? Border.all(color: AppColors.primaryRose, width: 2) : null,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Center(
          child: Text(
            day?.toString() ?? '',
            style: TextStyle(
              color: textColor,
              fontWeight: isToday ? FontWeight.bold : FontWeight.normal,
              fontSize: 14,
            ),
          ),
        ),
      ),
    );
  }
}

/// Symptom chip for displaying symptoms
class SymptomChip extends StatelessWidget {
  final String label;
  final String emoji;
  final bool selected;
  final VoidCallback? onTap;

  const SymptomChip({
    super.key,
    required this.label,
    required this.emoji,
    this.selected = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 8,
        ),
        decoration: BoxDecoration(
          color: selected ? AppColors.primaryRose : Colors.grey.shade200,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(emoji, style: const TextStyle(fontSize: 16)),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                color: selected ? Colors.white : Colors.grey.shade700,
                fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Flow intensity selector
class FlowIntensitySelector extends StatelessWidget {
  final String selectedFlow;
  final ValueChanged<String> onFlowSelected;

  const FlowIntensitySelector({
    super.key,
    required this.selectedFlow,
    required this.onFlowSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _buildFlowButton('Light', '🩸', selectedFlow == 'Light'),
        _buildFlowButton('Medium', '🩸🩸', selectedFlow == 'Medium'),
        _buildFlowButton('Heavy', '🩸🩸🩸', selectedFlow == 'Heavy'),
      ],
    );
  }

  Widget _buildFlowButton(String label, String emoji, bool selected) {
    return GestureDetector(
      onTap: () => onFlowSelected(label),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: selected ? AppColors.primaryRose : Colors.grey.shade200,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 24)),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: selected ? Colors.white : Colors.grey.shade700,
                fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Mood selector with emoji
class MoodSelector extends StatelessWidget {
  final String? selectedMood;
  final ValueChanged<String> onMoodSelected;

  const MoodSelector({
    super.key,
    this.selectedMood,
    required this.onMoodSelected,
  });

  @override
  Widget build(BuildContext context) {
    const moods = [
      ('😊', 'Great'),
      ('😐', 'Good'),
      ('😕', 'Okay'),
      ('😢', 'Sad'),
      ('😤', 'Frustrated'),
      ('😰', 'Anxious'),
    ];

    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: moods.map((mood) {
        final (emoji, label) = mood;
        final isSelected = selectedMood == label;
        return GestureDetector(
          onTap: () => onMoodSelected(label),
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              border: Border.all(
                color: isSelected ? AppColors.primaryRose : Colors.grey.shade300,
                width: isSelected ? 2 : 1,
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                Text(emoji, style: const TextStyle(fontSize: 28)),
                const SizedBox(height: 4),
                Text(
                  label,
                  style: const TextStyle(fontSize: 10),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}

/// Barrel file for widgets
