import 'package:flutter/material.dart';

import '../../../../data/models/wallet_card.dart';
import 'wallet_card_view.dart';

/// A swipeable deck of cards. Swipe the front card left or right
/// (or tap it) to send it to the back of the stack.
class CardStack extends StatefulWidget {
  const CardStack({
    super.key,
    required this.cards,
    required this.onFrontChanged,
    this.hidden = false,
  });

  final List<WalletCard> cards;
  final ValueChanged<int> onFrontChanged;
  final bool hidden;

  @override
  State<CardStack> createState() => _CardStackState();
}

class _CardStackState extends State<CardStack> with SingleTickerProviderStateMixin {
  late List<int> _order = List.generate(widget.cards.length, (i) => i);
  late final AnimationController _flyOut = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 260),
  );

  double _dragX = 0;
  double _flyFrom = 0;
  double _flyTo = 0;

  static const _offsetStep = 22.0;
  static const _scaleStep = 0.07;

  @override
  void didUpdateWidget(covariant CardStack oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.cards.length != widget.cards.length) {
      _order = List.generate(widget.cards.length, (i) => i);
    }
  }

  @override
  void dispose() {
    _flyOut.dispose();
    super.dispose();
  }

  Future<void> _sendToBack(double direction) async {
    final width = MediaQuery.sizeOf(context).width;
    _flyFrom = _dragX;
    _flyTo = direction * width;
    _flyOut.addListener(_onFly);
    await _flyOut.forward(from: 0);
    _flyOut.removeListener(_onFly);
    setState(() {
      _order = [..._order.skip(1), _order.first];
      _dragX = 0;
    });
    widget.onFrontChanged(_order.first);
  }

  void _onFly() {
    setState(() {
      _dragX = _flyFrom + (_flyTo - _flyFrom) * Curves.easeOut.transform(_flyOut.value);
    });
  }

  @override
  Widget build(BuildContext context) {
    if (widget.cards.isEmpty) return const SizedBox.shrink();
    final visible = _order.take(3).toList();

    return LayoutBuilder(
      builder: (context, constraints) {
        final cardHeight = constraints.maxWidth / 1.7;
        return SizedBox(
          height: cardHeight + _offsetStep * (visible.length - 1),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              for (var depth = visible.length - 1; depth >= 0; depth--)
                _buildCard(visible[depth], depth, constraints.maxWidth),
            ],
          ),
        );
      },
    );
  }

  Widget _buildCard(int cardIndex, int depth, double width) {
    final isFront = depth == 0;
    // As the front card is dragged, cards behind ease forward.
    final progress = (_dragX.abs() / (width * 0.6)).clamp(0.0, 1.0);
    final effectiveDepth = isFront ? 0.0 : depth - progress;

    Widget card = WalletCardView(
      card: widget.cards[cardIndex],
      hidden: widget.hidden,
    );

    if (isFront) {
      card = GestureDetector(
        onTap: widget.cards.length > 1 ? () => _sendToBack(-1) : null,
        onHorizontalDragUpdate: (d) => setState(() => _dragX += d.delta.dx),
        onHorizontalDragEnd: (d) {
          final v = d.primaryVelocity ?? 0;
          if (widget.cards.length > 1 && (_dragX.abs() > width * 0.25 || v.abs() > 800)) {
            _sendToBack(_dragX == 0 ? v.sign : _dragX.sign);
          } else {
            setState(() => _dragX = 0);
          }
        },
        child: Transform.translate(
          offset: Offset(_dragX, 0),
          child: Transform.rotate(angle: _dragX / width * 0.25, child: card),
        ),
      );
    }

    return AnimatedPositioned(
      key: ValueKey(widget.cards[cardIndex].id),
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
      left: 0,
      right: 0,
      top: (2 - effectiveDepth).clamp(0, 2) * _offsetStep -
          (3 - _order.take(3).length) * _offsetStep,
      child: AnimatedScale(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
        scale: 1 - effectiveDepth * _scaleStep,
        alignment: Alignment.topCenter,
        child: card,
      ),
    );
  }
}
