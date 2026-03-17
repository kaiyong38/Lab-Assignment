import 'package:flutter/material.dart';

/// A card widget with +/- buttons to adjust an integer value.
class NumericInputCard extends StatelessWidget {
  const NumericInputCard({
    super.key,
    required this.label,
    required this.value,
    required this.unit,
    required this.icon,
    required this.onDecrement,
    required this.onIncrement,
    this.minValue = 1,
    this.maxValue = 9999,
  });

  final String label;
  final int value;
  final String unit;
  final IconData icon;
  final VoidCallback onDecrement;
  final VoidCallback onIncrement;
  final int minValue;
  final int maxValue;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: theme.colorScheme.primary, size: 28),
            const SizedBox(height: 6),
            Text(
              label,
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              '$value',
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.primary,
              ),
            ),
            if (unit.isNotEmpty)
              Text(
                unit,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _StepButton(
                  icon: Icons.remove,
                  onPressed: value > minValue ? onDecrement : null,
                ),
                _StepButton(
                  icon: Icons.add,
                  onPressed: value < maxValue ? onIncrement : null,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({required this.icon, this.onPressed});

  final IconData icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return IconButton.filled(
      icon: Icon(icon),
      onPressed: onPressed,
      style: IconButton.styleFrom(
        backgroundColor: onPressed != null
            ? theme.colorScheme.primaryContainer
            : theme.colorScheme.surfaceContainerHighest,
        foregroundColor: onPressed != null
            ? theme.colorScheme.onPrimaryContainer
            : theme.colorScheme.onSurfaceVariant,
        shape: const CircleBorder(),
      ),
    );
  }
}
