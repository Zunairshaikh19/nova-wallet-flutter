import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../data/models/contact.dart';
import '../../state/wallet_provider.dart';
import '../../widgets/avatar.dart';
import 'amount_screen.dart';

/// Step 1 of the send money flow: pick who to pay.
class SendMoneyScreen extends StatefulWidget {
  const SendMoneyScreen({super.key});

  @override
  State<SendMoneyScreen> createState() => _SendMoneyScreenState();
}

class _SendMoneyScreenState extends State<SendMoneyScreen> {
  String _query = '';

  void _pick(Contact c) => Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => AmountScreen(contact: c)),
      );

  @override
  Widget build(BuildContext context) {
    final contacts = context.watch<WalletProvider>().contacts;
    final filtered = contacts
        .where((c) =>
            c.name.toLowerCase().contains(_query.toLowerCase()) ||
            c.handle.toLowerCase().contains(_query.toLowerCase()))
        .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Send money')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          TextField(
            onChanged: (v) => setState(() => _query = v),
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search_rounded, color: AppColors.textSecondary),
              hintText: 'Name, @handle or phone',
            ),
          ),
          const SizedBox(height: 24),
          const Text('Recent', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
          const SizedBox(height: 14),
          SizedBox(
            height: 86,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: contacts.length,
              separatorBuilder: (_, __) => const SizedBox(width: 16),
              itemBuilder: (_, i) {
                final c = contacts[i];
                return GestureDetector(
                  onTap: () => _pick(c),
                  child: Column(
                    children: [
                      Hero(tag: 'avatar_${c.id}', child: ContactAvatar(contact: c, radius: 28)),
                      const SizedBox(height: 6),
                      Text(c.name.split(' ').first, style: const TextStyle(fontSize: 12)),
                    ],
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 20),
          const Text('All contacts', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
          const SizedBox(height: 6),
          if (filtered.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 32),
              child: Center(
                child: Text('No contacts found', style: TextStyle(color: AppColors.textSecondary)),
              ),
            ),
          for (final c in filtered)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: ContactAvatar(contact: c, radius: 22),
              title: Text(c.name, style: const TextStyle(fontWeight: FontWeight.w600)),
              subtitle: Text(c.handle, style: const TextStyle(color: AppColors.textSecondary)),
              trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.textSecondary),
              onTap: () => _pick(c),
            ),
        ],
      ),
    );
  }
}
