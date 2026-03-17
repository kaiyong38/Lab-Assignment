import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../models/travel_plan.dart';
import '../widgets/section_header.dart';

class ResultScreen extends StatefulWidget {
  const ResultScreen({
    super.key,
    required this.plan,
    required this.imageBytes,
    required this.recommendationsJson,
  });

  final TravelPlan plan;
  final Uint8List imageBytes;
  final String recommendationsJson;

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  Map<String, dynamic> _data = {};
  String? _parseError;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _parseJson();
  }

  void _parseJson() {
    try {
      // Strip possible markdown code fences
      String raw = widget.recommendationsJson.trim();
      if (raw.startsWith('```')) {
        raw = raw.replaceAll(RegExp(r'```json|```'), '').trim();
      }
      _data = jsonDecode(raw) as Map<String, dynamic>;
    } catch (e) {
      _parseError = e.toString();
      debugPrint('JSON parse error: $e\nRaw: ${widget.recommendationsJson}');
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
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
        title: Text(
          widget.plan.destination,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: theme.colorScheme.onPrimary,
          labelColor: theme.colorScheme.onPrimary,
          unselectedLabelColor: theme.colorScheme.onPrimary.withValues(alpha: 0.6),
          tabs: const [
            Tab(icon: Icon(Icons.image), text: 'Poster'),
            Tab(icon: Icon(Icons.explore), text: 'Plan'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _PosterTab(
            imageBytes: widget.imageBytes,
            plan: widget.plan,
          ),
          _PlanTab(
            data: _data,
            plan: widget.plan,
            parseError: _parseError,
          ),
        ],
      ),
    );
  }
}

// ─── Poster Tab ───────────────────────────────────────────────────────────────

class _PosterTab extends StatelessWidget {
  const _PosterTab({required this.imageBytes, required this.plan});

  final Uint8List imageBytes;
  final TravelPlan plan;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SingleChildScrollView(
      child: Column(
        children: [
          // Trip summary chips
          Padding(
            padding: const EdgeInsets.all(16),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: [
                _InfoChip(
                  icon: Icons.calendar_today,
                  label: '${plan.tripDuration} days',
                ),
                _InfoChip(
                  icon: Icons.account_balance_wallet,
                  label: 'RM ${plan.budget.toStringAsFixed(0)}',
                ),
                _InfoChip(
                  icon: Icons.group,
                  label: '${plan.participants} pax',
                ),
                _InfoChip(
                  icon: Icons.star,
                  label: plan.travelType,
                ),
              ],
            ),
          ),

          // AI-generated poster
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Card(
              elevation: 8,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.all(14),
                    color: theme.colorScheme.primaryContainer,
                    child: Row(
                      children: [
                        Icon(
                          Icons.auto_awesome,
                          color: theme.colorScheme.onPrimaryContainer,
                          size: 18,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'AI-Generated Travel Poster',
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: theme.colorScheme.onPrimaryContainer,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Image.memory(
                    imageBytes,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, _) => Container(
                      height: 200,
                      color: theme.colorScheme.surfaceContainerHighest,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.broken_image,
                            size: 48,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                          const SizedBox(height: 8),
                          Text('Failed to load image',
                              style: theme.textTheme.bodySmall),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 24),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              'Swipe right to see your personalised travel recommendations →',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                fontStyle: FontStyle.italic,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

// ─── Plan Tab (Recommendations) ───────────────────────────────────────────────

class _PlanTab extends StatelessWidget {
  const _PlanTab({
    required this.data,
    required this.plan,
    this.parseError,
  });

  final Map<String, dynamic> data;
  final TravelPlan plan;
  final String? parseError;

  @override
  Widget build(BuildContext context) {

    if (parseError != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, color: Colors.red, size: 48),
              const SizedBox(height: 12),
              const Text('Failed to parse AI recommendations.',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text(parseError!, style: const TextStyle(fontSize: 12)),
            ],
          ),
        ),
      );
    }

    if (data.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // ── Trip Summary Card ──────────────────────────────────────────
          _SummaryCard(data: data, plan: plan),
          const SizedBox(height: 16),

          // ── Budget Breakdown ───────────────────────────────────────────
          _BudgetCard(data: data),
          const SizedBox(height: 16),

          // ── Accommodation ──────────────────────────────────────────────
          if (data['accommodation'] != null)
            _AccommodationCard(
                accommodation: data['accommodation'] as Map<String, dynamic>),
          const SizedBox(height: 16),

          // ── Top Attractions ────────────────────────────────────────────
          if (data['top_attractions'] != null &&
              (data['top_attractions'] as List).isNotEmpty)
            _AttractionsCard(attractions: data['top_attractions'] as List),
          const SizedBox(height: 16),

          // ── Food ───────────────────────────────────────────────────────
          if (data['food_recommendations'] != null &&
              (data['food_recommendations'] as List).isNotEmpty)
            _FoodCard(food: data['food_recommendations'] as List),
          const SizedBox(height: 16),

          // ── Transportation ─────────────────────────────────────────────
          if (data['transportation'] != null)
            _TransportCard(
                transport: data['transportation'] as Map<String, dynamic>),
          const SizedBox(height: 16),

          // ── Travel Tips ────────────────────────────────────────────────
          if (data['travel_tips'] != null &&
              (data['travel_tips'] as List).isNotEmpty)
            _ListCard(
              icon: Icons.lightbulb,
              title: 'Travel Tips',
              items: data['travel_tips'] as List,
              colour: Colors.amber,
            ),
          const SizedBox(height: 16),

          // ── Packing Essentials ─────────────────────────────────────────
          if (data['packing_essentials'] != null &&
              (data['packing_essentials'] as List).isNotEmpty)
            _ListCard(
              icon: Icons.luggage,
              title: 'Packing Essentials',
              items: data['packing_essentials'] as List,
              colour: Colors.teal,
            ),
          const SizedBox(height: 16),

          // ── Best Time to Visit ─────────────────────────────────────────
          if (data['best_time_to_visit'] != null)
            _BestTimeCard(bestTime: data['best_time_to_visit'].toString()),

          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

// ─── Sub-cards ─────────────────────────────────────────────────────────────────

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.data, required this.plan});

  final Map<String, dynamic> data;
  final TravelPlan plan;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionHeader(title: 'Trip Overview', icon: Icons.summarize),
            if (data['trip_summary'] != null)
              Text(
                data['trip_summary'].toString(),
                style: theme.textTheme.bodyMedium,
              ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _InfoChip(
                  icon: Icons.calendar_today,
                  label: '${plan.tripDuration} days',
                ),
                _InfoChip(
                  icon: Icons.account_balance_wallet,
                  label: 'RM ${plan.budget.toStringAsFixed(0)} total',
                ),
                _InfoChip(
                  icon: Icons.group,
                  label: '${plan.participants} travellers',
                ),
                _InfoChip(
                  icon: Icons.star,
                  label: plan.travelType,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _BudgetCard extends StatelessWidget {
  const _BudgetCard({required this.data});

  final Map<String, dynamic> data;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dailyBudget = data['daily_budget_per_person'];

    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      color: theme.colorScheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(Icons.account_balance_wallet,
                color: theme.colorScheme.onPrimaryContainer, size: 36),
            const SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Daily Budget Per Person',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: theme.colorScheme.onPrimaryContainer,
                  ),
                ),
                Text(
                  dailyBudget != null ? 'RM ${dailyBudget.toString()}' : 'N/A',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.onPrimaryContainer,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _AccommodationCard extends StatelessWidget {
  const _AccommodationCard({required this.accommodation});

  final Map<String, dynamic> accommodation;

  @override
  Widget build(BuildContext context) {

    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionHeader(title: 'Accommodation', icon: Icons.hotel),
            _DataRow(label: 'Type', value: accommodation['type']?.toString()),
            _DataRow(
                label: 'Recommendation',
                value: accommodation['recommendation']?.toString()),
            _DataRow(
              label: 'Cost per night',
              value: accommodation['estimated_cost_per_night'] != null
                  ? 'RM ${accommodation['estimated_cost_per_night']}'
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}

class _AttractionsCard extends StatelessWidget {
  const _AttractionsCard({required this.attractions});

  final List attractions;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionHeader(title: 'Top Attractions', icon: Icons.camera_alt),
            ...attractions.asMap().entries.map((entry) {
              final item = entry.value as Map<String, dynamic>;
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primaryContainer,
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          '${entry.key + 1}',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: theme.colorScheme.onPrimaryContainer,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item['name']?.toString() ?? '',
                            style: theme.textTheme.labelLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          if (item['description'] != null)
                            Text(
                              item['description'].toString(),
                              style: theme.textTheme.bodySmall,
                            ),
                          if (item['entry_fee_rm'] != null)
                            Chip(
                              label: Text('RM ${item['entry_fee_rm']}'),
                              avatar: const Icon(Icons.confirmation_num,
                                  size: 14),
                              materialTapTargetSize:
                                  MaterialTapTargetSize.shrinkWrap,
                              padding: EdgeInsets.zero,
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}

class _FoodCard extends StatelessWidget {
  const _FoodCard({required this.food});

  final List food;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionHeader(
                title: 'Food Recommendations', icon: Icons.restaurant),
            ...food.map((item) {
              final f = item as Map<String, dynamic>;
              return ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.fastfood),
                title: Text(
                  f['meal_type']?.toString() ?? '',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(f['suggestion']?.toString() ?? ''),
                trailing: f['estimated_cost_rm'] != null
                    ? Text(
                        'RM ${f['estimated_cost_rm']}',
                        style: TextStyle(
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      )
                    : null,
              );
            }),
          ],
        ),
      ),
    );
  }
}

class _TransportCard extends StatelessWidget {
  const _TransportCard({required this.transport});

  final Map<String, dynamic> transport;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionHeader(
                title: 'Transportation', icon: Icons.directions_bus),
            _DataRow(
                label: 'Getting There',
                value: transport['getting_there']?.toString()),
            _DataRow(
                label: 'Local Transport',
                value: transport['local_transport']?.toString()),
            _DataRow(
              label: 'Estimated Cost',
              value: transport['estimated_cost_rm'] != null
                  ? 'RM ${transport['estimated_cost_rm']}'
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}

class _ListCard extends StatelessWidget {
  const _ListCard({
    required this.icon,
    required this.title,
    required this.items,
    required this.colour,
  });

  final IconData icon;
  final String title;
  final List items;
  final Color colour;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionHeader(title: title, icon: icon),
            ...items.map(
              (item) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.check_circle, color: colour, size: 18),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(item.toString()),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BestTimeCard extends StatelessWidget {
  const _BestTimeCard({required this.bestTime});

  final String bestTime;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      color: theme.colorScheme.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(Icons.wb_sunny,
                color: theme.colorScheme.onSecondaryContainer, size: 32),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Best Time to Visit',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: theme.colorScheme.onSecondaryContainer,
                    ),
                  ),
                  Text(
                    bestTime,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.onSecondaryContainer,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Shared helpers ────────────────────────────────────────────────────────────

class _DataRow extends StatelessWidget {
  const _DataRow({required this.label, this.value});

  final String label;
  final String? value;

  @override
  Widget build(BuildContext context) {
    if (value == null || value!.isEmpty) return const SizedBox.shrink();

    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: RichText(
        text: TextSpan(
          style: theme.textTheme.bodyMedium,
          children: [
            TextSpan(
              text: '$label: ',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            TextSpan(text: value),
          ],
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Chip(
      avatar: Icon(icon, size: 14, color: theme.colorScheme.primary),
      label: Text(label, style: const TextStyle(fontSize: 12)),
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      padding: const EdgeInsets.symmetric(horizontal: 4),
    );
  }
}
