import 'dart:math' as math;

import 'package:day_board/core/ui/theme/app_colors.dart';
import 'package:day_board/features/entertainment/domain/entertainment_snapshot.dart';
import 'package:day_board/features/entertainment/domain/tarot_card.dart';
import 'package:day_board/features/entertainment/presentation/entertainment_l10n.dart';
import 'package:day_board/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

String tarotSymbol(TarotCard card) {
  if (card.arcana == TarotArcana.major) {
    return '✦';
  }
  return switch (card.suit!) {
    TarotSuit.wands => '🔥',
    TarotSuit.cups => '💧',
    TarotSuit.swords => '⚔',
    TarotSuit.pentacles => '🪙',
  };
}

Future<void> showTarotRevealDialog(
  BuildContext context,
  TarotDraw draw,
) {
  final animationsDisabled = MediaQuery.disableAnimationsOf(context);
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: context.l10n.actionClose,
    barrierColor: context.appColors.ink.withValues(alpha: 0.6),
    transitionDuration: animationsDisabled
        ? Duration.zero
        : const Duration(milliseconds: 280),
    pageBuilder: (context, animation, secondaryAnimation) =>
        _TarotRevealDialog(draw: draw),
    transitionBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
      );
      return FadeTransition(
        opacity: curved,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.97, end: 1).animate(curved),
          child: child,
        ),
      );
    },
  );
}

class _TarotRevealDialog extends StatelessWidget {
  const _TarotRevealDialog({required this.draw});

  final TarotDraw draw;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final card = TarotDeck.byId(draw.cardId);

    return Material(
      key: const Key('tarot-reveal-dialog'),
      color: context.appColors.background,
      child: SafeArea(
        child: Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 12, 12, 0),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      l10n.tarotRevealTitle,
                      style: theme.textTheme.titleLarge,
                    ),
                  ),
                  IconButton(
                    key: const Key('tarot-reveal-close'),
                    onPressed: () => Navigator.of(context).pop(),
                    tooltip: l10n.actionClose,
                    icon: Icon(Icons.close),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                  child: card == null
                      ? Text(l10n.failureUnavailable)
                      : _TarotCardReveal(card: card),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  key: const Key('tarot-reveal-done'),
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(l10n.actionClose),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TarotCardReveal extends StatelessWidget {
  const _TarotCardReveal({required this.card});

  final TarotCard card;

  @override
  Widget build(BuildContext context) {
    final animationsDisabled = MediaQuery.disableAnimationsOf(context);

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: animationsDisabled
          ? Duration.zero
          : const Duration(milliseconds: 700),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        final angle = (1 - value) * math.pi;
        final showFront = value >= 0.5;
        return Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.001)
            ..rotateY(angle),
          child: showFront
              ? _CardFront(card: card)
              : const _CardBack(),
        );
      },
    );
  }
}

class _CardFront extends StatelessWidget {
  const _CardFront({required this.card});

  final TarotCard card;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    return Container(
      key: Key('tarot-reveal-card-${card.id}'),
      width: 340,
      constraints: const BoxConstraints(maxWidth: 340),
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: <Color>[context.appColors.primaryDark, context.appColors.primary],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(28),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: context.appColors.primary.withValues(alpha: 0.28),
            blurRadius: 40,
            offset: const Offset(0, 18),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(
            l10n.tarotCardOfDay,
            style: theme.textTheme.labelLarge?.copyWith(
              color: context.appColors.onPrimary.withValues(alpha: 0.8),
              letterSpacing: 1.4,
            ),
          ),
          const SizedBox(height: 28),
          Text(
            tarotSymbol(card),
            style: theme.textTheme.displayLarge?.copyWith(
              color: context.appColors.onPrimary,
              fontSize: 88,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            tarotCardName(card, l10n),
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineSmall?.copyWith(
              color: context.appColors.onPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.tarotUpright,
            style: theme.textTheme.labelMedium?.copyWith(
              color: context.appColors.onPrimary.withValues(alpha: 0.8),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            tarotCardMeaning(card, l10n),
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: context.appColors.onPrimary,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _CardBack extends StatelessWidget {
  const _CardBack();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 340,
      height: 420,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: <Color>[context.appColors.primaryDark, context.appColors.primary],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: context.appColors.border, width: 2),
      ),
      alignment: Alignment.center,
      child: Icon(
        Icons.auto_awesome,
        color: context.appColors.onPrimary,
        size: 64,
      ),
    );
  }
}
