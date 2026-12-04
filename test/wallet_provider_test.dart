import 'package:flutter_test/flutter_test.dart';
import 'package:nova_wallet/data/repositories/mock_wallet_repository.dart';
import 'package:nova_wallet/presentation/state/wallet_provider.dart';

void main() {
  test('sendMoney deducts balance and prepends a transaction', () async {
    final wallet = WalletProvider(MockWalletRepository());
    await wallet.load();
    final before = wallet.selectedCard!.balance;
    final txCount = wallet.transactions.length;

    await wallet.sendMoney(to: wallet.contacts.first, amount: 100);

    expect(wallet.selectedCard!.balance, before - 100);
    expect(wallet.transactions.length, txCount + 1);
    expect(wallet.transactions.first.title, wallet.contacts.first.name);
  });
}
