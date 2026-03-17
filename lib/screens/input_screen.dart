import 'package:flutter/material.dart';
import '../models/travel_plan.dart';
import '../services/image_generation_service.dart';
import '../services/travel_ai_service.dart';
import '../widgets/numeric_input_card.dart';
import '../widgets/section_header.dart';
import 'result_screen.dart';

class InputScreen extends StatefulWidget {
  const InputScreen({super.key});

  @override
  State<InputScreen> createState() => _InputScreenState();
}

class _InputScreenState extends State<InputScreen> {
  // ── Numeric state ──────────────────────────────────────────────────────────
  int _tripDuration = 5;
  int _budget = 3000;
  int _participants = 2;

  // ── Text controllers ───────────────────────────────────────────────────────
  final TextEditingController _destinationController = TextEditingController();

  // ── Travel type ────────────────────────────────────────────────────────────
  String _travelType = 'Mid-Range';
  static const List<String> _travelTypes = ['Budget', 'Mid-Range', 'Luxury'];

  // ── Budget step helpers ────────────────────────────────────────────────────
  int get _budgetStep => _budget >= 10000 ? 1000 : (_budget >= 1000 ? 500 : 100);

  void _incrementBudget() => setState(() => _budget += _budgetStep);
  void _decrementBudget() {
    setState(() {
      final newBudget = _budget - _budgetStep;
      _budget = newBudget < 100 ? 100 : newBudget;
    });
  }

  // ── Generate ───────────────────────────────────────────────────────────────
  Future<void> _generate() async {
    final destination = _destinationController.text.trim();
    if (destination.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a destination.'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    final plan = TravelPlan(
      tripDuration: _tripDuration,
      budget: _budget.toDouble(),
      participants: _participants,
      destination: destination,
      travelType: _travelType,
    );

    // Show loading dialog
    if (mounted) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => const _LoadingDialog(),
      );
    }

    try {
      // Run both API calls concurrently for speed
      final results = await Future.wait([
        ImageGenerationService.generateImage(plan.toImagePrompt()),
        TravelAiService.generateRecommendations(plan.toAiPrompt()),
      ]);

      if (mounted) {
        Navigator.pop(context); // close loading dialog
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ResultScreen(
              plan: plan,
              imageBytes: results[0] as dynamic,
              recommendationsJson: results[1] as String,
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        Navigator.pop(context); // close loading dialog
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _destinationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      appBar: AppBar(
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: theme.colorScheme.onPrimary,
        title: const Text(
          'AI Travel Planner',
          style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1),
        ),
        centerTitle: true,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ── Hero banner ────────────────────────────────────────────────
            _HeroBanner(),
            const SizedBox(height: 24),

            // ── Destination ────────────────────────────────────────────────
            const SectionHeader(
              title: 'Destination',
              icon: Icons.location_on,
            ),
            TextField(
              controller: _destinationController,
              decoration: InputDecoration(
                hintText: 'e.g. Bali, Paris, Kyoto…',
                prefixIcon: const Icon(Icons.travel_explore),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
              ),
              textCapitalization: TextCapitalization.words,
            ),
            const SizedBox(height: 24),

            // ── Numeric inputs ─────────────────────────────────────────────
            const SectionHeader(
              title: 'Trip Details',
              icon: Icons.tune,
            ),
            Row(
              children: [
                Expanded(
                  child: NumericInputCard(
                    label: 'Trip Duration',
                    value: _tripDuration,
                    unit: 'days',
                    icon: Icons.calendar_today,
                    minValue: 1,
                    maxValue: 365,
                    onDecrement: () => setState(() => _tripDuration--),
                    onIncrement: () => setState(() => _tripDuration++),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: NumericInputCard(
                    label: 'Participants',
                    value: _participants,
                    unit: 'people',
                    icon: Icons.group,
                    minValue: 1,
                    maxValue: 50,
                    onDecrement: () => setState(() => _participants--),
                    onIncrement: () => setState(() => _participants++),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Budget ─ full-width card
            NumericInputCard(
              label: 'Travel Budget',
              value: _budget,
              unit: 'RM',
              icon: Icons.account_balance_wallet,
              minValue: 100,
              maxValue: 999999,
              onDecrement: _decrementBudget,
              onIncrement: _incrementBudget,
            ),
            const SizedBox(height: 24),

            // ── Travel type ────────────────────────────────────────────────
            const SectionHeader(
              title: 'Type of Travel',
              icon: Icons.star,
            ),
            _TravelTypeSelector(
              selected: _travelType,
              types: _travelTypes,
              onChanged: (val) => setState(() => _travelType = val),
            ),
            const SizedBox(height: 32),

            // ── Generate button ────────────────────────────────────────────
            SizedBox(
              height: 56,
              child: ElevatedButton.icon(
                onPressed: _generate,
                icon: const Icon(Icons.auto_awesome),
                label: const Text(
                  'GENERATE MY TRAVEL PLAN',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 1),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.colorScheme.primary,
                  foregroundColor: theme.colorScheme.onPrimary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  elevation: 4,
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

// ─── Hero Banner ──────────────────────────────────────────────────────────────

class _HeroBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      height: 130,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          colors: [
            theme.colorScheme.primary,
            theme.colorScheme.tertiary,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Stack(
        children: [
          // Decorative circles
          Positioned(
            right: -20,
            top: -20,
            child: Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.08),
              ),
            ),
          ),
          Positioned(
            left: -10,
            bottom: -30,
            child: Container(
              width: 90,
              height: 90,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.06),
              ),
            ),
          ),
          // Content
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                const Icon(Icons.flight_takeoff, color: Colors.white, size: 48),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Plan Your Dream Trip',
                        style: theme.textTheme.titleLarge?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Powered by AI image generation\n& personalised recommendations',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: Colors.white.withValues(alpha: 0.85),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Travel Type Selector ─────────────────────────────────────────────────────

class _TravelTypeSelector extends StatelessWidget {
  const _TravelTypeSelector({
    required this.selected,
    required this.types,
    required this.onChanged,
  });

  final String selected;
  final List<String> types;
  final ValueChanged<String> onChanged;

  static const Map<String, IconData> _icons = {
    'Budget': Icons.savings,
    'Mid-Range': Icons.hotel,
    'Luxury': Icons.diamond,
  };

  static const Map<String, Color> _colours = {
    'Budget': Colors.green,
    'Mid-Range': Colors.blue,
    'Luxury': Colors.amber,
  };

  @override
  Widget build(BuildContext context) {
    return Row(
      children: types
          .map((type) => Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: _TypeChip(
                    label: type,
                    icon: _icons[type]!,
                    colour: _colours[type]!,
                    isSelected: selected == type,
                    onTap: () => onChanged(type),
                  ),
                ),
              ))
          .toList(),
    );
  }
}

class _TypeChip extends StatelessWidget {
  const _TypeChip({
    required this.label,
    required this.icon,
    required this.colour,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final Color colour;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: isSelected ? colour.withValues(alpha: 0.2) : Colors.transparent,
          border: Border.all(
            color: isSelected ? colour : Colors.grey.withValues(alpha: 0.4),
            width: isSelected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Icon(icon, color: isSelected ? colour : Colors.grey, size: 26),
            const SizedBox(height: 6),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? colour : Colors.grey,
                fontWeight:
                    isSelected ? FontWeight.bold : FontWeight.normal,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Loading Dialog ───────────────────────────────────────────────────────────

class _LoadingDialog extends StatelessWidget {
  const _LoadingDialog();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(color: theme.colorScheme.primary),
            const SizedBox(height: 20),
            Text(
              'Creating your travel plan…',
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              'Generating AI poster & recommendations',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
