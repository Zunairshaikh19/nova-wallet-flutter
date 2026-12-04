import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../data/models/wallet_card.dart';

class WalletCardView extends StatelessWidget {
  const WalletCardView({super.key, required this.card, this.hidden = false});

  final WalletCard card;
  final bool hidden;

  @override
  Widget build(BuildContext context) {
    final colors =
        AppColors.cardGradients[card.gradientIndex % AppColors.cardGradients.length];
    return AspectRatio(
      aspectRatio: 1.7,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(26),
          gradient: LinearGradient(
            colors: colors,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: [
            BoxShadow(
              color: colors.first.withValues(alpha: 0.35),
              blurRadius: 24,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(26),
          child: Stack(
            children: [
              // Decorative circles.
              Positioned(right: -40, top: -50, child: _circle(180, 0.10)),
              Positioned(left: -30, bottom: -70, child: _circle(160, 0.07)),
              Padding(
                padding: const EdgeInsets.all(22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          card.label.toUpperCase(),
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.8),
                            letterSpacing: 1.6,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const Spacer(),
                        _NetworkLogo(network: card.network),
                      ],
                    ),
                    const Spacer(),
                    Text(
                      hidden ? r'$ ••••••' : Formatters.currency(card.balance),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Text(
                          '••••  ••••  ••••  ${card.last4}',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.9),
                            letterSpacing: 1.2,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          card.expiry,
                          style: TextStyle(color: Colors.white.withValues(alpha: 0.8)),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _circle(double size, double alpha) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withValues(alpha: alpha),
        ),
      );
}

class _NetworkLogo extends StatelessWidget {
  const _NetworkLogo({required this.network});

  final CardNetwork network;

  @override
  Widget build(BuildContext context) {
    if (network == CardNetwork.visa) {
      return const Text(
        'VISA',
        style: TextStyle(
          color: Colors.white,
          fontSize: 20,
          fontWeight: FontWeight.w900,
          fontStyle: FontStyle.italic,
          letterSpacing: 1,
        ),
      );
    }
    // Generic two-circle mark.
    return SizedBox(
      width: 44,
      height: 28,
      child: Stack(
        children: [
          Positioned(left: 0, child: _dot(const Color(0xFFEB001B))),
          Positioned(right: 0, child: _dot(const Color(0xFFF79E1B).withValues(alpha: 0.9))),
        ],
      ),
    );
  }

  Widget _dot(Color c) => Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(color: c, shape: BoxShape.circle),
      );
}
