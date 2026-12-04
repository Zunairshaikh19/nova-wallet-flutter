import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/models/transaction.dart';
import '../../state/wallet_provider.dart';
import '../../widgets/transaction_tile.dart';

enum _Filter { all, incoming, outgoing }

class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key});

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  _Filter _filter = _Filter.all;
  String _query = '';

  List<Transaction> _apply(List<Transaction> all) {
    return all.where((t) {
      final matchesFilter = switch (_filter) {
        _Filter.all => true,
        _Filter.incoming => t.isIncoming,
        _Filter.outgoing => !t.isIncoming,
      };
      final q = _query.toLowerCase();
      final matchesQuery = q.isEmpty ||
          t.title.toLowerCase().contains(q) ||
          t.subtitle.toLowerCase().contains(q) ||
          t.category.label.toLowerCase().contains(q);
      return matchesFilter && matchesQuery;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final wallet = context.watch<WalletProvider>();
    final items = _apply(wallet.transactions);

    // Group by calendar day, keeping order (already newest first).
    final groups = <String, List<Transaction>>{};
    for (final t in items) {
      groups.putIfAbsent(Formatters.dayLabel(t.date), () => []).add(t);
    }

    return SafeArea(
      bottom: false,
      child: CustomScrollView(
        slivers: [
          const SliverAppBar(floating: true, title: Text('Activity')),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
              child: Column(
                children: [
                  TextField(
                    onChanged: (v) => setState(() => _query = v),
                    decoration: const InputDecoration(
                      hintText: 'Search transactions',
                      prefixIcon: Icon(Icons.search_rounded, color: AppColors.textSecondary),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      for (final f in _Filter.values) ...[
                        ChoiceChip(
                          label: Text(switch (f) {
                            _Filter.all => 'All',
                            _Filter.incoming => 'Income',
                            _Filter.outgoing => 'Expenses',
                          }),
                          selected: _filter == f,
                          showCheckmark: false,
                          onSelected: (_) => setState(() => _filter = f),
                        ),
                        const SizedBox(width: 8),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),
          if (items.isEmpty)
            const SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: Text('No transactions match', style: TextStyle(color: AppColors.textSecondary)),
              ),
            ),
          for (final entry in groups.entries) ...[
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(entry.key,
                        style: const TextStyle(color: AppColors.textSecondary, fontWeight: FontWeight.w600)),
                    Text(
                      Formatters.signedCurrency(entry.value.fold(0.0, (s, t) => s + t.signedAmount)),
                      style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              sliver: SliverList.builder(
                itemCount: entry.value.length,
                itemBuilder: (_, i) {
                  final tx = entry.value[i];
                  return TransactionTile(tx: tx, onTap: () => showTransactionDetails(context, tx));
                },
              ),
            ),
          ],
          const SliverToBoxAdapter(child: SizedBox(height: 120)),
        ],
      ),
    );
  }
}
