import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/models/contact.dart';
import '../../state/wallet_provider.dart';
import '../../widgets/avatar.dart';
import 'success_screen.dart';

/// Step 2: enter an amount with a custom keypad, then confirm.
class AmountScreen extends StatefulWidget {
  const AmountScreen({super.key, required this.contact, this.initialAmount});

  final Contact contact;
  final double? initialAmount;

  @override
  State<AmountScreen> createState() => _AmountScreenState();
}

class _AmountScreenState extends State<AmountScreen> {
  late String _input = widget.initialAmount?.toStringAsFixed(2) ?? '0';
  final _note = TextEditingController();
  bool _sending = false;

  double get _amount => double.tryParse(_input) ?? 0;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  void _press(String key) {
    HapticFeedback.selectionClick();
    setState(() {
      if (key == '⌫') {
        _input = _input.length <= 1 ? '0' : _input.substring(0, _input.length - 1);
        return;
      }
      if (key == '.' && _input.contains('.')) return;
      if (_input.contains('.') && _input.split('.').last.length >= 2) return;
      if (_input.replaceAll('.', '').length >= 7) return;
      _input = (_input == '0' && key != '.') ? key : _input + key;
    });
  }

  Future<void> _confirm() async {
    final wallet = context.read<WalletProvider>();
    final card = wallet.selectedCard!;
    if (_amount > card.balance) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Insufficient balance on selected card')),
      );
      return;
    }
    final ok = await showModalBottomSheet<bool>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => _ConfirmSheet(
        contact: widget.contact,
        amount: _amount,
        cardLabel: '${card.label} •••• ${card.last4}',
      ),
    );
    if (ok != true || !mounted) return;

    setState(() => _sending = true);
    final tx = await wallet.sendMoney(to: widget.contact, amount: _amount, note: _note.text);
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => SuccessScreen(tx: tx, contact: widget.contact)),
      (route) => route.isFirst,
    );
  }

  @override
  Widget build(BuildContext context) {
    final wallet = context.watch<WalletProvider>();
    final card = wallet.selectedCard!;

    return Scaffold(
      appBar: AppBar(title: const Text('Enter amount')),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 8),
            Hero(tag: 'avatar_${widget.contact.id}', child: ContactAvatar(contact: widget.contact, radius: 34)),
            const SizedBox(height: 10),
            Text(widget.contact.name, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
            Text(widget.contact.handle, style: const TextStyle(color: AppColors.textSecondary)),
            const Spacer(),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 120),
              transitionBuilder: (child, anim) => ScaleTransition(scale: anim, child: child),
              child: Text(
                '\$$_input',
                key: ValueKey(_input),
                style: const TextStyle(fontSize: 48, fontWeight: FontWeight.w800),
              ),
            ),
            const SizedBox(height: 6),
            _CardSelector(wallet: wallet),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
              child: TextField(
                controller: _note,
                decoration: const InputDecoration(
                  hintText: "What's it for? (optional)",
                  prefixIcon: Icon(Icons.edit_note_rounded, color: AppColors.textSecondary),
                ),
              ),
            ),
            const Spacer(),
            _Keypad(onKey: _press),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 12),
              child: FilledButton(
                onPressed: _amount > 0 && !_sending ? _confirm : null,
                child: _sending
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white),
                      )
                    : Text(_amount > 0
                        ? 'Send ${Formatters.currency(_amount)}'
                        : 'Enter an amount'),
              ),
            ),
            Text(
              'Available: ${Formatters.currency(card.balance)}',
              style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}

class _CardSelector extends StatelessWidget {
  const _CardSelector({required this.wallet});

  final WalletProvider wallet;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<int>(
      color: AppColors.surfaceHigh,
      onSelected: wallet.selectCard,
      itemBuilder: (_) => [
        for (var i = 0; i < wallet.cards.length; i++)
          PopupMenuItem(
            value: i,
            child: Text('${wallet.cards[i].label} •••• ${wallet.cards[i].last4}'),
          ),
      ],
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.credit_card_rounded, size: 18, color: AppColors.primary),
            const SizedBox(width: 8),
            Text('${wallet.selectedCard!.label} •••• ${wallet.selectedCard!.last4}'),
            const Icon(Icons.expand_more_rounded, color: AppColors.textSecondary),
          ],
        ),
      ),
    );
  }
}

class _Keypad extends StatelessWidget {
  const _Keypad({required this.onKey});

  final ValueChanged<String> onKey;

  static const _keys = ['1', '2', '3', '4', '5', '6', '7', '8', '9', '.', '0', '⌫'];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: GridView.count(
        crossAxisCount: 3,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        childAspectRatio: 2.1,
        children: [
          for (final k in _keys)
            InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () => onKey(k),
              child: Center(
                child: k == '⌫'
                    ? const Icon(Icons.backspace_outlined)
                    : Text(k, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w600)),
              ),
            ),
        ],
      ),
    );
  }
}

class _ConfirmSheet extends StatelessWidget {
  const _ConfirmSheet({required this.contact, required this.amount, required this.cardLabel});

  final Contact contact;
  final double amount;
  final String cardLabel;

  @override
  Widget build(BuildContext context) {
    const fee = 0.0;
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('Confirm transfer',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
          const SizedBox(height: 20),
          _line('To', contact.name),
          _line('From', cardLabel),
          _line('Amount', Formatters.currency(amount)),
          _line('Fee', fee == 0 ? 'Free' : Formatters.currency(fee)),
          const Divider(height: 28, color: AppColors.surfaceHigh),
          _line('Total', Formatters.currency(amount + fee), bold: true),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: () => Navigator.pop(context, true),
            icon: const Icon(Icons.fingerprint_rounded),
            label: const Text('Confirm & send'),
          ),
        ],
      ),
    );
  }

  Widget _line(String a, String b, {bool bold = false}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(a, style: const TextStyle(color: AppColors.textSecondary)),
            Text(b, style: TextStyle(fontWeight: bold ? FontWeight.w800 : FontWeight.w600, fontSize: bold ? 18 : 14)),
          ],
        ),
      );
}
