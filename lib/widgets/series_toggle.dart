import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';

class SeriesToggle extends StatelessWidget {
  final bool isF1Selected;
  final ValueChanged<bool> onChanged;

  const SeriesToggle({
    super.key,
    required this.isF1Selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final palette = PitWallPalette.of(context);
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: palette.border),
        boxShadow: palette.cardShadow,
      ),
      child: Row(
        children: [
          Expanded(
            child: _ToggleItem(
              label: 'Formula 1',
              isActive: isF1Selected,
              activeColor: AppColors.f1Red,
              activeTextColor: Colors.white,
              inactiveTextColor: palette.textSecondary,
              onTap: () => onChanged(true),
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: _ToggleItem(
              label: 'MotoGP',
              isActive: !isF1Selected,
              activeColor: AppColors.motoGpOrange,
              activeTextColor: Colors.white,
              inactiveTextColor: palette.textSecondary,
              onTap: () => onChanged(false),
            ),
          ),
        ],
      ),
    );
  }
}

class _ToggleItem extends StatelessWidget {
  final String label;
  final bool isActive;
  final Color activeColor;
  final Color activeTextColor;
  final Color inactiveTextColor;
  final VoidCallback onTap;

  const _ToggleItem({
    required this.label,
    required this.isActive,
    required this.activeColor,
    required this.activeTextColor,
    required this.inactiveTextColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        curve: Curves.easeOut,
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
        decoration: BoxDecoration(
          color: isActive ? activeColor : Colors.transparent,
          borderRadius: BorderRadius.circular(999),
          boxShadow: isActive
              ? [
                  BoxShadow(
                    color: activeColor.withValues(alpha: 0.30),
                    blurRadius: 12,
                    spreadRadius: 0,
                  ),
                ]
              : null,
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: AppTextStyles.labelMd(
            color: isActive ? activeTextColor : inactiveTextColor,
            fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
