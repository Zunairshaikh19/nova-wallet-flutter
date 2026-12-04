import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../state/wallet_provider.dart';

class InsightsScreen extends StatefulWidget {
  const InsightsScreen({super.key});

  @override
  State<InsightsScreen> createState() => _InsightsScreenState();
}

class _InsightsScreenState extends State<InsightsScreen> {
  int _touched = -1;

  @override
  Widget build(BuildContext context) {
    final wallet = context.watch<WalletProvider>();
    final categories = wallet.spendingByCategory;
    final total = categories.fold(0.0, (s, e) => s + e.value);
    final weekly = wallet.weeklySpending;

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 120),
        children: [
          const SizedBox(height: kToolbarHeight, child: Align(
            alignment: Alignment.centerLeft,
            child: Text('Insights', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
          )),
          _card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Spending · last 30 days', style: TextStyle(color: AppColors.textSecondary)),
                const SizedBox(height: 4),
                Text(Formatters.currency(total),
                    style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
                const SizedBox(height: 12),
                SizedBox(
                  height: 220,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      PieChart(
                        PieChartData(
                          sectionsSpace: 3,
                          centerSpaceRadius: 64,
                          pieTouchData: PieTouchData(
                            touchCallback: (event, resp) {
                              setState(() {
                                _touched = (!event.isInterestedForInteractions ||
                                        resp?.touchedSection == null)
                                    ? -1
                                    : resp!.touchedSection!.touchedSectionIndex;
                              });
                            },
                          ),
                          sections: [
                            for (var i = 0; i < categories.length; i++)
                              PieChartSectionData(
                                value: categories[i].value,
                                color: AppColors.categoryColors[
                                    categories[i].key.index % AppColors.categoryColors.length],
                                radius: i == _touched ? 34 : 26,
                                showTitle: false,
                              ),
                          ],
                        ),
                        duration: const Duration(milliseconds: 250),
                      ),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            _touched >= 0 && _touched < categories.length
                                ? categories[_touched].key.label
                                : 'Top category',
                            style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                          ),
                          Text(
                            categories.isEmpty
                                ? '-'
                                : '${((_touched >= 0 && _touched < categories.length ? categories[_touched].value : categories.first.value) / total * 100).round()}%',
                            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                for (final e in categories) _CategoryRow(category: e.key.label, icon: e.key.icon,
                    color: AppColors.categoryColors[e.key.index % AppColors.categoryColors.length],
                    amount: e.value, share: total == 0 ? 0 : e.value / total),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('This week', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                const SizedBox(height: 4),
                Text(
                  'Avg ${Formatters.currency(weekly.reduce((a, b) => a + b) / 7)} / day',
                  style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                ),
                const SizedBox(height: 20),
                SizedBox(height: 180, child: _WeeklyBarChart(values: weekly)),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _TipCard(wallet: wallet),
        ],
      ),
    );
  }

  Widget _card({required Widget child}) => Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(24)),
        child: child,
      );
}

class _CategoryRow extends StatelessWidget {
  const _CategoryRow({
    required this.category,
    required this.icon,
    required this.color,
    required this.amount,
    required this.share,
  });

  final String category;
  final IconData icon;
  final Color color;
  final double amount;
  final double share;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(category, style: const TextStyle(fontWeight: FontWeight.w600)),
                    Text(Formatters.currency(amount), style: const TextStyle(fontWeight: FontWeight.w600)),
                  ],
                ),
                const SizedBox(height: 6),
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: share),
                  duration: const Duration(milliseconds: 800),
                  curve: Curves.easeOutCubic,
                  builder: (_, v, __) => ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: v,
                      minHeight: 6,
                      color: color,
                      backgroundColor: AppColors.surfaceHigh,
                    ),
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

class _WeeklyBarChart extends StatelessWidget {
  const _WeeklyBarChart({required this.values});

  final List<double> values;

  @override
  Widget build(BuildContext context) {
    final maxY = values.fold(0.0, (m, v) => v > m ? v : m);
    final today = DateTime.now();

    return BarChart(
      BarChartData(
        maxY: maxY == 0 ? 10 : maxY * 1.25,
        gridData: const FlGridData(show: false),
        borderData: FlBorderData(show: false),
        barTouchData: BarTouchData(
          touchTooltipData: BarTouchTooltipData(
            getTooltipColor: (_) => AppColors.surfaceHigh,
            getTooltipItem: (group, _, rod, __) => BarTooltipItem(
              Formatters.currency(rod.toY),
              const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
            ),
          ),
        ),
        titlesData: FlTitlesData(
          leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                final day = today.subtract(Duration(days: 6 - value.toInt()));
                return Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    DateFormat('E').format(day).substring(0, 2),
                    style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                  ),
                );
              },
            ),
          ),
        ),
        barGroups: [
          for (var i = 0; i < values.length; i++)
            BarChartGroupData(
              x: i,
              barRods: [
                BarChartRodData(
                  toY: values[i],
                  width: 18,
                  borderRadius: BorderRadius.circular(6),
                  color: i == values.length - 1 ? AppColors.primary : AppColors.primary.withValues(alpha: 0.35),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _TipCard extends StatelessWidget {
  const _TipCard({required this.wallet});

  final WalletProvider wallet;

  @override
  Widget build(BuildContext context) {
    final top = wallet.spendingByCategory.firstOrNull;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          colors: [AppColors.secondary.withValues(alpha: 0.25), AppColors.primary.withValues(alpha: 0.25)],
        ),
      ),
      child: Row(
        children: [
          const Icon(Icons.lightbulb_rounded, color: AppColors.accent, size: 32),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              top == null
                  ? 'No spending yet this month. Nice!'
                  : 'You spent most on ${top.key.label.toLowerCase()} (${Formatters.currency(top.value)}). '
                      'Setting a monthly limit could save you around ${Formatters.currency(top.value * 0.15)}.',
              style: const TextStyle(height: 1.4),
            ),
          ),
        ],
      ),
    );
  }
}
