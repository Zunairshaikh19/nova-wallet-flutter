import '../mock/mock_data.dart';
import '../models/contact.dart';
import '../models/transaction.dart';
import '../models/wallet_card.dart';
import 'wallet_repository.dart';

class MockWalletRepository implements WalletRepository {
  static const _latency = Duration(milliseconds: 600);

  @override
  Future<List<WalletCard>> fetchCards() async {
    await Future<void>.delayed(_latency);
    return MockData.cards;
  }

  @override
  Future<List<Transaction>> fetchTransactions() async {
    await Future<void>.delayed(_latency);
    return MockData.transactions()..sort((a, b) => b.date.compareTo(a.date));
  }

  @override
  Future<List<Contact>> fetchContacts() async {
    await Future<void>.delayed(_latency);
    return MockData.contacts;
  }

  @override
  Future<Transaction> sendMoney({
    required Contact to,
    required double amount,
    required String cardId,
    String? note,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 1400));
    return Transaction(
      id: 'tx_${DateTime.now().microsecondsSinceEpoch}',
      title: to.name,
      subtitle: (note == null || note.isEmpty) ? 'Transfer' : note,
      amount: amount,
      date: DateTime.now(),
      category: TxCategory.transfer,
      type: TxType.outgoing,
    );
  }
}
