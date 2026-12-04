import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/transaction.dart';

class TransactionTile extends StatelessWidget {
  const TransactionTile({super.key, required this.tx, this.onTap});

  final Transaction tx;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final color = AppColors
        .categoryColors[tx.category.index % AppColors.categoryColors.length];
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(tx.category.icon, color: color),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tx.title,
                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${tx.subtitle} · ${Formatters.time(tx.date)}',
                    style: const TextStyle(color: AppColors.textSecondary, fontSize: 12.5),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            Text(
              Formatters.signedCurrency(tx.signedAmount),
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: tx.isIncoming ? AppColors.secondary : AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Bottom sheet with the full details of a transaction.
Future<void> showTransactionDetails(BuildContext context, Transaction tx) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (_) => Padding(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.textSecondary.withValues(alpha: 0.4),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 24),
          CircleAvatar(
            radius: 30,
            backgroundColor: AppColors.surfaceHigh,
            child: Icon(tx.category.icon, color: AppColors.primary, size: 28),
          ),
          const SizedBox(height: 14),
          Text(tx.title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          Text(
            Formatters.signedCurrency(tx.signedAmount),
            style: TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.w800,
              color: tx.isIncoming ? AppColors.secondary : AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 24),
          _row('Status', 'Completed'),
          _row('Category', tx.category.label),
          _row('Note', tx.subtitle),
          _row('Date', '${Formatters.dayLabel(tx.date)}, ${Formatters.time(tx.date)}'),
          _row('Reference', tx.id.toUpperCase()),
        ],
      ),
    ),
  );
}

Widget _row(String label, String value) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: AppColors.textSecondary)),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
