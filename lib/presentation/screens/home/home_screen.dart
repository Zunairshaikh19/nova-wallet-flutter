import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../state/wallet_provider.dart';
import '../../widgets/section_header.dart';
import '../../widgets/transaction_tile.dart';
import '../qr/my_qr_screen.dart';
import '../qr/qr_scan_screen.dart';
import '../send/send_money_screen.dart';
import 'widgets/card_stack.dart';
import 'widgets/quick_actions.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.onSeeAll});

  final VoidCallback onSeeAll;

  void _push(BuildContext context, Widget page) =>
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));

  @override
  Widget build(BuildContext context) {
    final wallet = context.watch<WalletProvider>();

    if (wallet.state != LoadState.ready) {
      return const Center(child: CircularProgressIndicator());
    }

    return SafeArea(
      bottom: false,
      child: RefreshIndicator(
        onRefresh: wallet.load,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 120),
          children: [
            _Header(onBell: () {}),
            const SizedBox(height: 24),
            _BalanceSummary(wallet: wallet),
            const SizedBox(height: 22),
            CardStack(
              cards: wallet.cards,
              hidden: wallet.balanceHidden,
              onFrontChanged: wallet.selectCard,
            ),
            const SizedBox(height: 8),
            const Center(
              child: Text(
                'Swipe or tap a card to switch',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
              ),
            ),
            const SizedBox(height: 24),
            QuickActions(
              actions: [
                QuickAction(Icons.send_rounded, 'Send', () => _push(context, const SendMoneyScreen())),
                QuickAction(Icons.call_received_rounded, 'Request', () => _push(context, const MyQrScreen())),
                QuickAction(Icons.qr_code_scanner_rounded, 'Scan', () => _push(context, const QrScanScreen())),
                QuickAction(Icons.add_card_rounded, 'Top up', () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Top up is a demo action')),
                  );
                }),
              ],
            ),
            const SizedBox(height: 28),
            SectionHeader(title: 'Recent activity', action: 'See all', onAction: onSeeAll),
            for (final tx in wallet.transactions.take(5))
              TransactionTile(tx: tx, onTap: () => showTransactionDetails(context, tx)),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.onBell});

  final VoidCallback onBell;

  @override
  Widget build(BuildContext context) {
    final hour = DateTime.now().hour;
    final greeting = hour < 12
        ? 'Good morning'
        : hour < 17
            ? 'Good afternoon'
            : 'Good evening';
    return Row(
      children: [
        const CircleAvatar(
          radius: 22,
          backgroundColor: AppColors.surfaceHigh,
          child: Text('ZS', style: TextStyle(fontWeight: FontWeight.w700)),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(greeting, style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
              const Text('Zunair Shaikh', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
            ],
          ),
        ),
        IconButton.filledTonal(
          onPressed: onBell,
          style: IconButton.styleFrom(backgroundColor: AppColors.surface),
          icon: const Badge(smallSize: 8, child: Icon(Icons.notifications_none_rounded)),
        ),
      ],
    );
  }
}

class _BalanceSummary extends StatelessWidget {
  const _BalanceSummary({required this.wallet});

  final WalletProvider wallet;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text('Total balance', style: TextStyle(color: AppColors.textSecondary)),
            const SizedBox(width: 6),
            GestureDetector(
              onTap: wallet.toggleBalance,
              child: Icon(
                wallet.balanceHidden ? Icons.visibility_off_rounded : Icons.visibility_rounded,
                size: 18,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: wallet.totalBalance),
          duration: const Duration(milliseconds: 900),
          curve: Curves.easeOutCubic,
          builder: (_, value, __) => Text(
            wallet.balanceHidden ? r'$ ••••••' : Formatters.currency(value),
            style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w800, letterSpacing: -0.5),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            _pill(Icons.arrow_downward_rounded, Formatters.compact(wallet.monthIncome), AppColors.secondary),
            const SizedBox(width: 10),
            _pill(Icons.arrow_upward_rounded, Formatters.compact(wallet.monthSpent), AppColors.danger),
            const SizedBox(width: 10),
            const Text('last 30 days', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
          ],
        ),
      ],
    );
  }

  Widget _pill(IconData icon, String text, Color color) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 4),
            Text(text, style: TextStyle(color: color, fontWeight: FontWeight.w600, fontSize: 12.5)),
          ],
        ),
      );
}
