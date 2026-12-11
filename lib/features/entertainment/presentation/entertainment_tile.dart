import 'package:day_board/core/domain/app_failure.dart';
import 'package:day_board/core/domain/zodiac_sign.dart';
import 'package:day_board/core/ui/format/zodiac_l10n.dart';
import 'package:day_board/core/ui/theme/app_colors.dart';
import 'package:day_board/core/ui/widgets/section_tile.dart';
import 'package:day_board/features/entertainment/domain/entertainment_snapshot.dart';
import 'package:day_board/features/entertainment/domain/tarot_card.dart';
import 'package:day_board/features/entertainment/presentation/entertainment_bloc.dart';
import 'package:day_board/features/entertainment/presentation/entertainment_l10n.dart';
import 'package:day_board/features/entertainment/presentation/entertainment_rules_dialog.dart';
import 'package:day_board/l10n/app_localizations.dart';
import 'package:day_board/l10n/l10n.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

class EntertainmentTile extends StatelessWidget {
  const EntertainmentTile({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SectionTile(
      key: const Key('entertainment-tile'),
      title: l10n.entertainmentTitle,
      icon: Icons.auto_awesome_outlined,
      action: IconButton(
        key: const Key('entertainment-rules-button'),
        onPressed: () => showEntertainmentRulesDialog(context),
        tooltip: l10n.entertainmentRules,
        icon: const Icon(Icons.info_outline),
      ),
      child: BlocBuilder<EntertainmentBloc, EntertainmentState>(
        builder: (context, state) {
          if (state is EntertainmentLoading) {
            return const SizedBox(
              height: 180,
              child: Center(child: CircularProgressIndicator()),
            );
          }
          if (state is! EntertainmentReady) {
            return const SizedBox.shrink();
          }
          final bloc = context.read<EntertainmentBloc>();
          final sign = state.sign;
          final l10n = context.l10n;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.pinkSurface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: <Widget>[
                    const Icon(
                      Icons.celebration_outlined,
                      size: 16,
                      color: AppColors.muted,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        l10n.entertainmentDisclaimer,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 4,
                children: <Widget>[
                  Text(
                    l10n.entertainmentToday,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  if (sign != null)
                    Text(
                      '· ${sign.symbol} ${sign.label(l10n)}',
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                ],
              ),
              const SizedBox(height: 12),
              _HoroscopeSection(state: state),
              if (sign != null) ...<Widget>[
                const SizedBox(height: 16),
                _AffirmationSection(sign: sign),
              ],
              const SizedBox(height: 16),
              LayoutBuilder(
                builder: (context, constraints) {
                  final wide = constraints.maxWidth >= 620;
                  final tarot = _TarotSection(
                    draw: state.tarot,
                    onDraw: () {
                      bloc.add(const TarotDrawRequested());
                    },
                  );
                  final dice = _DiceSection(
                    roll: state.dice,
                    onRoll: () {
                      bloc.add(const DiceRollRequested());
                    },
                  );
                  if (!wide) {
                    return Column(
                      children: <Widget>[
                        tarot,
                        const SizedBox(height: 12),
                        dice,
                      ],
                    );
                  }
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Expanded(child: tarot),
                      const SizedBox(width: 12),
                      Expanded(child: dice),
                    ],
                  );
                },
              ),
              if (state.isSaving) ...<Widget>[
                const SizedBox(height: 10),
                const LinearProgressIndicator(minHeight: 2),
              ],
              if (state.saveFailure != null) ...<Widget>[
                const SizedBox(height: 10),
                Text(
                  l10n.entertainmentSaveFailed,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.error,
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _HoroscopeSection extends StatelessWidget {
  const _HoroscopeSection({required this.state});

  final EntertainmentReady state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final horoscope = state.horoscope;

    if (horoscope is HoroscopeLoading) {
      return _SectionSurface(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(l10n.horoscopeTitle, style: theme.textTheme.titleSmall),
            const SizedBox(height: 10),
            const LinearProgressIndicator(minHeight: 2),
            const SizedBox(height: 10),
            const _SkeletonLine(widthFactor: 0.9),
            const SizedBox(height: 6),
            const _SkeletonLine(widthFactor: 0.7),
          ],
        ),
      );
    }

    if (horoscope is HoroscopeFailure) {
      return _SectionSurface(
        key: const Key('horoscope-error'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    l10n.horoscopeTitle,
                    style: theme.textTheme.titleSmall,
                  ),
                ),
                TextButton(
                  key: const Key('horoscope-retry'),
                  onPressed: () {
                    context.read<EntertainmentBloc>().add(
                      const HoroscopeRetryRequested(),
                    );
                  },
                  child: Text(l10n.actionRetry),
                ),
              ],
            ),
            Text(
              horoscope.failure.localizedMessage(l10n),
              style: theme.textTheme.bodySmall,
            ),
            if (horoscope.failure is UnauthorizedFailure) ...<Widget>[
              const SizedBox(height: 8),
              Text(
                l10n.horoscopeSetupBody,
                key: const Key('horoscope-setup-body'),
                style: theme.textTheme.labelSmall?.copyWith(
                  color: AppColors.muted,
                ),
              ),
            ],
            if (horoscope.failure is NetworkFailure) ...<Widget>[
              const SizedBox(height: 8),
              Text(
                l10n.horoscopeCorsHint,
                key: const Key('horoscope-cors-hint'),
                style: theme.textTheme.labelSmall?.copyWith(
                  color: AppColors.muted,
                ),
              ),
            ],
            if (horoscope.failure is PaymentRequiredFailure) ...<Widget>[
              const SizedBox(height: 8),
              Text(
                l10n.horoscopeBalanceHint,
                key: const Key('horoscope-balance-hint'),
                style: theme.textTheme.labelSmall?.copyWith(
                  color: AppColors.muted,
                ),
              ),
            ],
          ],
        ),
      );
    }

    final value = (horoscope as HoroscopeLoaded).horoscope;
    final compatible = _compatibleLabel(value.compatibleSign, l10n);
    return _SectionSurface(
      key: const Key('horoscope-section'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  l10n.horoscopeTitle,
                  style: theme.textTheme.titleSmall,
                ),
              ),
              if (value.isDemo)
                Container(
                  key: const Key('horoscope-demo-badge'),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.pinkAccent,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    l10n.horoscopeDemo,
                    style: theme.textTheme.labelSmall,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(value.prediction, style: theme.textTheme.bodyMedium),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              _InfoChip(
                label:
                    '${l10n.horoscopeThemeLabel}: ${value.theme}',
              ),
              _InfoChip(label: l10n.horoscopeEnergy(value.rating)),
              _InfoChip(
                label: l10n.horoscopeLuckyColor(value.luckyColor),
              ),
              _InfoChip(
                label: l10n.horoscopeLuckyNumber(value.luckyNumber),
              ),
              _InfoChip(
                label: l10n.horoscopeCompatible(compatible),
              ),
              _InfoChip(label: l10n.horoscopeMoon(value.moonPhase)),
            ],
          ),
          if (value.moonPhaseEffect.isNotEmpty) ...<Widget>[
            const SizedBox(height: 8),
            Text(
              value.moonPhaseEffect,
              style: theme.textTheme.bodySmall,
            ),
          ],
          if (value.translationFallback) ...<Widget>[
            const SizedBox(height: 8),
            Text(
              l10n.horoscopeTranslationFallback,
              style: theme.textTheme.labelSmall?.copyWith(
                color: AppColors.muted,
              ),
            ),
          ],
          if (value.isDemo) ...<Widget>[
            const SizedBox(height: 8),
            Text(
              l10n.horoscopeDemoDateNote,
              style: theme.textTheme.labelSmall?.copyWith(
                color: AppColors.muted,
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _compatibleLabel(String raw, AppLocalizations l10n) {
    final normalized = raw.trim().toLowerCase();
    for (final sign in ZodiacSign.values) {
      if (sign.name == normalized) {
        return sign.label(l10n);
      }
    }
    return raw;
  }
}

class _AffirmationSection extends StatelessWidget {
  const _AffirmationSection({required this.sign});

  final ZodiacSign sign;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final text = affirmationFor(
      context.read<EntertainmentBloc>().clock.now(),
      sign,
      l10n,
    );
    return _SectionSurface(
      key: const Key('affirmation-section'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(l10n.affirmationTitle, style: theme.textTheme.titleSmall),
          const SizedBox(height: 8),
          Text(
            '«$text»',
            style: theme.textTheme.bodyMedium?.copyWith(
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }
}

class _TarotSection extends StatelessWidget {
  const _TarotSection({required this.draw, required this.onDraw});

  final TarotDraw? draw;
  final VoidCallback onDraw;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    return _SectionSurface(
      key: const Key('tarot-section'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(l10n.tarotTitle, style: theme.textTheme.titleSmall),
              ),
              if (draw != null)
                Text(
                  l10n.tarotCardOfDay,
                  style: theme.textTheme.labelSmall,
                ),
            ],
          ),
          const SizedBox(height: 10),
          if (draw == null) ...<Widget>[
            Text(l10n.tarotChooseCard, style: theme.textTheme.bodySmall),
            const SizedBox(height: 10),
            SizedBox(
              height: 112,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: 5,
                separatorBuilder: (context, index) => const SizedBox(width: 8),
                itemBuilder: (context, index) => _TarotBack(
                  index: index,
                  onTap: onDraw,
                ),
              ),
            ),
          ] else ...<Widget>[
            _RevealedTarot(draw: draw!),
            const SizedBox(height: 8),
            Text(
              l10n.tarotAlreadyDrawn,
              style: theme.textTheme.labelSmall?.copyWith(
                color: AppColors.muted,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _TarotBack extends StatelessWidget {
  const _TarotBack({required this.index, required this.onTap});

  final int index;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Semantics(
      button: true,
      label: l10n.tarotFaceDownCard(index + 1),
      child: InkWell(
        key: Key('tarot-card-back-$index'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          width: 64,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: <Color>[AppColors.primaryDark, AppColors.primary],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppColors.border),
          ),
          alignment: Alignment.center,
          child: const Icon(
            Icons.auto_awesome,
            color: AppColors.background,
            size: 24,
          ),
        ),
      ),
    );
  }
}

class _RevealedTarot extends StatelessWidget {
  const _RevealedTarot({required this.draw});

  final TarotDraw draw;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final card = TarotDeck.byId(draw.cardId);
    if (card == null) {
      return const SizedBox.shrink();
    }

    return AnimatedSwitcher(
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 350),
      child: Container(
        key: Key('tarot-revealed-${card.id}'),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: <Color>[AppColors.primary, AppColors.pinkAccent],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: <Widget>[
            Text(
              _symbol(card),
              style: theme.textTheme.headlineMedium?.copyWith(
                color: AppColors.background,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    tarotCardName(card, l10n),
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: AppColors.background,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    tarotCardMeaning(card, l10n),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppColors.background,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _symbol(TarotCard card) {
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
}

class _DiceSection extends StatelessWidget {
  const _DiceSection({required this.roll, required this.onRoll});

  final DiceRoll? roll;
  final VoidCallback onRoll;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    return _SectionSurface(
      key: const Key('dice-section'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(l10n.diceTitle, style: theme.textTheme.titleSmall),
          const SizedBox(height: 10),
          if (roll == null) ...<Widget>[
            Row(
              children: <Widget>[
                const _DieFace(value: null),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton.tonal(
                    key: const Key('dice-roll-button'),
                    onPressed: onRoll,
                    child: Text(l10n.diceRoll),
                  ),
                ),
              ],
            ),
          ] else ...<Widget>[
            Row(
              children: <Widget>[
                _DieFace(value: roll!.value),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    l10n.diceDayNumber(roll!.value),
                    key: const Key('dice-day-number'),
                    style: theme.textTheme.titleSmall,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              l10n.diceAlreadyRolled,
              style: theme.textTheme.labelSmall?.copyWith(
                color: AppColors.muted,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _DieFace extends StatelessWidget {
  const _DieFace({required this.value});

  final int? value;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 300),
      child: Container(
        key: ValueKey<int?>(value),
        width: 58,
        height: 58,
        decoration: BoxDecoration(
          color: AppColors.pinkSurface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border, width: 1.5),
        ),
        alignment: Alignment.center,
        child: Text(
          value == null ? '?' : '$value',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
      ),
    );
  }
}

class _SectionSurface extends StatelessWidget {
  const _SectionSurface({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.pinkSurface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: child,
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.border),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall,
      ),
    );
  }
}

class _SkeletonLine extends StatelessWidget {
  const _SkeletonLine({required this.widthFactor});

  final double widthFactor;

  @override
  Widget build(BuildContext context) {
    return FractionallySizedBox(
      widthFactor: widthFactor,
      alignment: Alignment.centerLeft,
      child: Container(
        height: 10,
        decoration: BoxDecoration(
          color: AppColors.border,
          borderRadius: BorderRadius.circular(999),
        ),
      ),
    );
  }
}
