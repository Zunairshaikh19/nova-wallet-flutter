import 'package:flutter/material.dart';

enum TxCategory {
  food('Food & Drinks', Icons.restaurant_rounded),
  shopping('Shopping', Icons.shopping_bag_rounded),
  transport('Transport', Icons.directions_car_rounded),
  bills('Bills', Icons.receipt_long_rounded),
  entertainment('Entertainment', Icons.movie_rounded),
  transfer('Transfer', Icons.swap_horiz_rounded),
  income('Income', Icons.account_balance_wallet_rounded);

  const TxCategory(this.label, this.icon);
  final String label;
  final IconData icon;
}

enum TxType { incoming, outgoing }

class Transaction {
  const Transaction({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.amount,
    required this.date,
    required this.category,
    required this.type,
  });

  final String id;
  final String title;
  final String subtitle;

  /// Always positive. Use [signedAmount] for display.
  final double amount;
  final DateTime date;
  final TxCategory category;
  final TxType type;

  bool get isIncoming => type == TxType.incoming;
  double get signedAmount => isIncoming ? amount : -amount;
}
