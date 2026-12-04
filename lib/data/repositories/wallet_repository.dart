import '../models/contact.dart';
import '../models/transaction.dart';
import '../models/wallet_card.dart';

/// Abstraction over the wallet data source. Swap [MockWalletRepository]
/// for a real API implementation without touching the UI.
abstract interface class WalletRepository {
  Future<List<WalletCard>> fetchCards();
  Future<List<Transaction>> fetchTransactions();
  Future<List<Contact>> fetchContacts();

  /// Sends money and returns the created transaction.
  Future<Transaction> sendMoney({
    required Contact to,
    required double amount,
    required String cardId,
    String? note,
  });
}
