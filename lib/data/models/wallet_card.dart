enum CardNetwork { visa, mastercard }

class WalletCard {
  const WalletCard({
    required this.id,
    required this.holder,
    required this.last4,
    required this.expiry,
    required this.balance,
    required this.network,
    required this.gradientIndex,
    this.label = 'Debit',
  });

  final String id;
  final String holder;
  final String last4;
  final String expiry;
  final double balance;
  final CardNetwork network;
  final int gradientIndex;
  final String label;

  WalletCard copyWith({double? balance}) => WalletCard(
        id: id,
        holder: holder,
        last4: last4,
        expiry: expiry,
        balance: balance ?? this.balance,
        network: network,
        gradientIndex: gradientIndex,
        label: label,
      );
}
