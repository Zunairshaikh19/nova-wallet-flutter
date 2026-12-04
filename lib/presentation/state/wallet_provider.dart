import 'package:flutter/foundation.dart';

import '../../data/models/contact.dart';
import '../../data/models/transaction.dart';
import '../../data/models/wallet_card.dart';
import '../../data/repositories/wallet_repository.dart';

enum LoadState { idle, loading, ready, error }

class WalletProvider extends ChangeNotifier {
  WalletProvider(this._repo);

  final WalletRepository _repo;

  LoadState state = LoadState.idle;
  List<WalletCard> cards = const [];
  List<Transaction> transactions = const [];
  List<Contact> contacts = const [];
  int selectedCardIndex = 0;
  bool balanceHidden = false;

  WalletCard? get selectedCard =>
      cards.isEmpty ? null : cards[selectedCardIndex.clamp(0, cards.length - 1)];

  double get totalBalance => cards.fold(0, (sum, c) => sum + c.balance);

  double get monthIncome => _monthSum(TxType.incoming);
  double get monthSpent => _monthSum(TxType.outgoing);

  /// Sum over the last 30 days.
  double _monthSum(TxType type) {
    final since = DateTime.now().subtract(const Duration(days: 30));
    return transactions
        .where((t) => t.type == type && t.date.isAfter(since))
        .fold(0, (sum, t) => sum + t.amount);
  }

  /// Spending per category over the last 30 days, sorted high to low.
  List<MapEntry<TxCategory, double>> get spendingByCategory {
    final since = DateTime.now().subtract(const Duration(days: 30));
    final map = <TxCategory, double>{};
    for (final t in transactions) {
      if (t.isIncoming || t.date.isBefore(since)) continue;
      map.update(t.category, (v) => v + t.amount, ifAbsent: () => t.amount);
    }
    return map.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
  }

  /// Spending for each of the last 7 days, oldest first.
  List<double> get weeklySpending {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return List.generate(7, (i) {
      final day = today.subtract(Duration(days: 6 - i));
      return transactions
          .where((t) =>
              !t.isIncoming &&
              t.date.year == day.year &&
              t.date.month == day.month &&
              t.date.day == day.day)
          .fold(0.0, (sum, t) => sum + t.amount);
    });
  }

  Future<void> load() async {
    state = LoadState.loading;
    notifyListeners();
    try {
      final results = await Future.wait([
        _repo.fetchCards(),
        _repo.fetchTransactions(),
        _repo.fetchContacts(),
      ]);
      cards = results[0] as List<WalletCard>;
      transactions = results[1] as List<Transaction>;
      contacts = results[2] as List<Contact>;
      state = LoadState.ready;
    } catch (_) {
      state = LoadState.error;
    }
    notifyListeners();
  }

  void selectCard(int index) {
    selectedCardIndex = index;
    notifyListeners();
  }

  void toggleBalance() {
    balanceHidden = !balanceHidden;
    notifyListeners();
  }

  Future<Transaction> sendMoney({
    required Contact to,
    required double amount,
    String? note,
  }) async {
    final card = selectedCard!;
    final tx = await _repo.sendMoney(
      to: to,
      amount: amount,
      cardId: card.id,
      note: note,
    );
    cards = [
      for (final c in cards)
        c.id == card.id ? c.copyWith(balance: c.balance - amount) : c,
    ];
    transactions = [tx, ...transactions];
    notifyListeners();
    return tx;
  }
}
