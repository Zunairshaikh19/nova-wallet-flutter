import '../models/contact.dart';
import '../models/transaction.dart';
import '../models/wallet_card.dart';

abstract final class MockData {
  static const cards = <WalletCard>[
    WalletCard(
      id: 'c1',
      holder: 'Zunair Shaikh',
      last4: '4821',
      expiry: '09/29',
      balance: 12480.50,
      network: CardNetwork.visa,
      gradientIndex: 0,
      label: 'Main',
    ),
    WalletCard(
      id: 'c2',
      holder: 'Zunair Shaikh',
      last4: '7710',
      expiry: '03/28',
      balance: 3260.00,
      network: CardNetwork.mastercard,
      gradientIndex: 1,
      label: 'Savings',
    ),
    WalletCard(
      id: 'c3',
      holder: 'Zunair Shaikh',
      last4: '0954',
      expiry: '11/27',
      balance: 845.20,
      network: CardNetwork.visa,
      gradientIndex: 2,
      label: 'Travel',
    ),
  ];

  static const contacts = <Contact>[
    Contact(id: 'u1', name: 'Ayesha Khan', handle: '@ayesha', colorIndex: 0),
    Contact(id: 'u2', name: 'Bilal Ahmed', handle: '@bilal.a', colorIndex: 1),
    Contact(id: 'u3', name: 'Sara Malik', handle: '@saram', colorIndex: 2),
    Contact(id: 'u4', name: 'Hamza Ali', handle: '@hamza', colorIndex: 3),
    Contact(id: 'u5', name: 'Fatima Noor', handle: '@fatima.n', colorIndex: 4),
    Contact(id: 'u6', name: 'Usman Tariq', handle: '@usman', colorIndex: 5),
  ];

  static List<Transaction> transactions() {
    final now = DateTime.now();
    DateTime ago(int days, int hour) =>
        DateTime(now.year, now.month, now.day - days, hour, (days * 7) % 60);

    const seed = <(String, String, double, TxCategory, TxType)>[
      ('Salary', 'Acme Corp', 4200, TxCategory.income, TxType.incoming),
      ('Starbucks', 'Coffee', 6.40, TxCategory.food, TxType.outgoing),
      ('Uber', 'Ride to office', 14.90, TxCategory.transport, TxType.outgoing),
      ('Netflix', 'Subscription', 15.99, TxCategory.entertainment, TxType.outgoing),
      ('Ayesha Khan', 'Dinner split', 32.00, TxCategory.transfer, TxType.incoming),
      ('Amazon', 'Headphones', 89.99, TxCategory.shopping, TxType.outgoing),
      ('K-Electric', 'Electricity bill', 64.30, TxCategory.bills, TxType.outgoing),
      ('KFC', 'Lunch', 11.50, TxCategory.food, TxType.outgoing),
      ('Careem', 'Airport ride', 22.75, TxCategory.transport, TxType.outgoing),
      ('Freelance', 'Upwork payout', 650, TxCategory.income, TxType.incoming),
      ('Daraz', 'Phone case', 9.99, TxCategory.shopping, TxType.outgoing),
      ('Spotify', 'Premium', 4.99, TxCategory.entertainment, TxType.outgoing),
      ('Bilal Ahmed', 'Cricket kit', 40.00, TxCategory.transfer, TxType.outgoing),
      ('PTCL', 'Internet bill', 29.00, TxCategory.bills, TxType.outgoing),
      ('Cinepax', 'Movie tickets', 18.00, TxCategory.entertainment, TxType.outgoing),
      ('Imtiaz', 'Groceries', 54.60, TxCategory.food, TxType.outgoing),
      ('Zara', 'Jacket', 120.00, TxCategory.shopping, TxType.outgoing),
      ('Shell', 'Fuel', 38.20, TxCategory.transport, TxType.outgoing),
      ('Sara Malik', 'Gift', 25.00, TxCategory.transfer, TxType.outgoing),
      ('Cashback', 'Card reward', 12.40, TxCategory.income, TxType.incoming),
    ];

    return [
      for (var i = 0; i < seed.length; i++)
        Transaction(
          id: 'tx_$i',
          title: seed[i].$1,
          subtitle: seed[i].$2,
          amount: seed[i].$3,
          category: seed[i].$4,
          type: seed[i].$5,
          date: ago((i * 1.4).round(), 9 + (i * 3) % 12),
        ),
      // Small daily spends so the weekly chart always has data.
      for (var d = 0; d < 7; d++)
        Transaction(
          id: 'tx_daily_$d',
          title: const ['Chai Shai', 'Foodpanda', 'Metro Bus', 'Gloria Jeans', 'Bykea', 'Pizza Hut', 'Cafe Aylanto'][d],
          subtitle: const ['Snacks', 'Dinner', 'Commute', 'Coffee', 'Ride', 'Lunch', 'Brunch'][d],
          amount: const [8.5, 27.4, 3.2, 12.8, 6.9, 34.0, 41.5][d],
          category: d.isEven ? TxCategory.food : TxCategory.transport,
          type: TxType.outgoing,
          date: ago(d, 13 + d),
        ),
    ];
  }
}
