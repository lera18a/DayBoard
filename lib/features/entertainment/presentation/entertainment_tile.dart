import 'dart:math' as math;

import 'package:day_board/core/domain/app_failure.dart';
import 'package:day_board/core/domain/zodiac_sign.dart';
import 'package:day_board/core/ui/format/app_date_format.dart';
import 'package:day_board/core/ui/format/zodiac_l10n.dart';
import 'package:day_board/core/ui/link_launcher.dart';
import 'package:day_board/core/ui/theme/app_colors.dart';
import 'package:day_board/core/ui/widgets/section_tile.dart';
import 'package:day_board/features/entertainment/domain/entertainment_snapshot.dart';
import 'package:day_board/features/entertainment/domain/tarot_card.dart';
import 'package:day_board/features/entertainment/presentation/entertainment_bloc.dart';
import 'package:day_board/features/entertainment/presentation/entertainment_l10n.dart';
import 'package:day_board/features/entertainment/presentation/entertainment_rules_dialog.dart';
import 'package:day_board/features/entertainment/presentation/tarot_reveal_dialog.dart';
import 'package:day_board/l10n/l10n.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

class EntertainmentTile extends StatelessWidget {
  const EntertainmentTile({
    super.key,
    this.linkLauncher = const UrlLinkLauncher(),
  });

  final LinkLauncher linkLauncher;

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
        icon: Icon(Icons.info_outline),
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
                  color: context.appColors.softSurface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: context.appColors.border),
                ),
                child: Row(
                  children: <Widget>[
                    Icon(
                      Icons.celebration_outlined,
                      size: 16,
                      color: context.appColors.muted,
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
              _HoroscopeSection(state: state, linkLauncher: linkLauncher),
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
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: Theme.of(context).colorScheme.error),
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
  const _HoroscopeSection({required this.state, required this.linkLauncher});

  final EntertainmentReady state;
  final LinkLauncher linkLauncher;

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
            if (horoscope.failure is NetworkFailure) ...<Widget>[
              const SizedBox(height: 8),
              Text(
                l10n.horoscopeCorsHint,
                key: const Key('horoscope-cors-hint'),
                style: theme.textTheme.labelSmall?.copyWith(
                  color: context.appColors.muted,
                ),
              ),
            ],
            if (horoscope.failure is UnauthorizedFailure) ...<Widget>[
              const SizedBox(height: 8),
              Text(
                l10n.horoscopeSetupBody,
                key: const Key('horoscope-setup-body'),
                style: theme.textTheme.labelSmall?.copyWith(
                  color: context.appColors.muted,
                ),
              ),
            ],
          ],
        ),
      );
    }

    final value = (horoscope as HoroscopeLoaded).horoscope;
    final locale = Localizations.localeOf(context);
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
              Text(
                formatDateLong(value.date, locale),
                style: theme.textTheme.labelSmall?.copyWith(
                  color: context.appColors.muted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(value.prediction, style: theme.textTheme.bodyMedium),
          if (value.translationFallback) ...<Widget>[
            const SizedBox(height: 8),
            Text(
              l10n.horoscopeTranslationFallback,
              key: const Key('horoscope-translation-note'),
              style: theme.textTheme.labelSmall?.copyWith(
                color: context.appColors.muted,
              ),
            ),
          ],
          const SizedBox(height: 10),
          InkWell(
            key: const Key('horoscope-attribution'),
            onTap: () =>
                linkLauncher.open(Uri.parse('https://freehoroscopeapi.com/')),
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Flexible(
                    child: Text(
                      l10n.horoscopeAttribution,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    Icons.open_in_new,
                    size: 12,
                    color: theme.colorScheme.primary,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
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

class _TarotSection extends StatefulWidget {
  const _TarotSection({required this.draw, required this.onDraw});

  final TarotDraw? draw;
  final VoidCallback onDraw;

  @override
  State<_TarotSection> createState() => _TarotSectionState();
}

class _TarotSectionState extends State<_TarotSection>
    with SingleTickerProviderStateMixin {
  late final AnimationController _selectionController;
  int? _selectedIndex;
  bool _revealing = false;

  @override
  void initState() {
    super.initState();
    _selectionController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 520),
    );
  }

  @override
  void dispose() {
    _selectionController.dispose();
    super.dispose();
  }

  Future<void> _select(int index) async {
    if (widget.draw != null || _revealing) {
      return;
    }
    setState(() {
      _selectedIndex = index;
      _revealing = true;
    });
    if (!MediaQuery.disableAnimationsOf(context)) {
      try {
        await _selectionController.forward(from: 0);
      } on Object {
        return;
      }
    }
    if (!mounted) {
      return;
    }
    widget.onDraw();
    final draw = await _waitForDraw();
    if (!mounted) {
      return;
    }
    setState(() => _revealing = false);
    if (draw != null) {
      await showTarotRevealDialog(context, draw);
    }
  }

  Future<TarotDraw?> _waitForDraw() async {
    final bloc = context.read<EntertainmentBloc>();
    final current = bloc.state;
    if (current is EntertainmentReady && current.tarot != null) {
      return current.tarot;
    }
    try {
      final next = await bloc.stream
          .firstWhere(
            (state) => state is EntertainmentReady && state.tarot != null,
          )
          .timeout(const Duration(seconds: 2));
      return (next as EntertainmentReady).tarot;
    } on Object {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final draw = widget.draw;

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
                Text(l10n.tarotCardOfDay, style: theme.textTheme.labelSmall),
            ],
          ),
          const SizedBox(height: 10),
          if (draw == null) ...<Widget>[
            Text(l10n.tarotChooseCard, style: theme.textTheme.bodySmall),
            const SizedBox(height: 10),
            SizedBox(
              height: 112,
              child: Row(
                children: <Widget>[
                  for (var index = 0; index < 5; index++) ...<Widget>[
                    if (index > 0) const SizedBox(width: 6),
                    Expanded(
                      child: _TarotBack(
                        index: index,
                        selected: _selectedIndex == index,
                        animation: _selectionController,
                        onTap: _revealing ? null : () => _select(index),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ] else ...<Widget>[
            InkWell(
              key: const Key('tarot-revealed-open'),
              onTap: () => showTarotRevealDialog(context, draw),
              borderRadius: BorderRadius.circular(14),
              child: _RevealedTarot(draw: draw),
            ),
            const SizedBox(height: 8),
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    l10n.tarotAlreadyDrawn,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: context.appColors.muted,
                    ),
                  ),
                ),
                Text(
                  l10n.tarotOpenDetails,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.primary,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _TarotBack extends StatelessWidget {
  const _TarotBack({
    required this.index,
    required this.selected,
    required this.animation,
    required this.onTap,
  });

  final int index;
  final bool selected;
  final Animation<double> animation;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Semantics(
      button: true,
      label: l10n.tarotFaceDownCard(index + 1),
      child: AnimatedBuilder(
        animation: animation,
        builder: (context, child) {
          final progress = selected ? animation.value : 0.0;
          final pulse = math.sin(progress * math.pi);
          return Transform.translate(
            offset: Offset(0, -10 * pulse),
            child: Transform.rotate(
              angle: 0.07 * pulse,
              child: Transform.scale(
                scale: 1 + 0.12 * pulse,
                child: child,
              ),
            ),
          );
        },
        child: InkWell(
          key: Key('tarot-card-back-$index'),
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: <Color>[context.appColors.primaryDark, context.appColors.primary],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: context.appColors.border),
            ),
            alignment: Alignment.center,
            child: Icon(
              Icons.auto_awesome,
              color: context.appColors.onPrimary,
              size: 24,
            ),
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

    return Container(
      key: Key('tarot-revealed-${card.id}'),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: <Color>[context.appColors.primaryDark, context.appColors.primary],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: <Widget>[
          Text(
            tarotSymbol(card),
            style: theme.textTheme.headlineMedium?.copyWith(
              color: context.appColors.onPrimary,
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
                    color: context.appColors.onPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  tarotCardMeaning(card, l10n),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: context.appColors.onPrimary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 4),
          Icon(
            Icons.open_in_full,
            size: 16,
            color: context.appColors.onPrimary,
          ),
        ],
      ),
    );
  }
}

class _DiceSection extends StatefulWidget {
  const _DiceSection({required this.roll, required this.onRoll});

  final DiceRoll? roll;
  final VoidCallback onRoll;

  @override
  State<_DiceSection> createState() => _DiceSectionState();
}

class _DiceSectionState extends State<_DiceSection>
    with SingleTickerProviderStateMixin {
  late final AnimationController _rollController;
  bool _rolling = false;
  int _tick = 0;

  @override
  void initState() {
    super.initState();
    _rollController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..addListener(() {
      if (mounted) {
        setState(() => _tick = (_rollController.value * 24).floor());
      }
    });
  }

  @override
  void didUpdateWidget(covariant _DiceSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.roll != null && _rolling) {
      _rolling = false;
    }
  }

  @override
  void dispose() {
    _rollController.dispose();
    super.dispose();
  }

  Future<void> _roll() async {
    if (_rolling || widget.roll != null) {
      return;
    }
    if (MediaQuery.disableAnimationsOf(context)) {
      widget.onRoll();
      return;
    }
    setState(() => _rolling = true);
    try {
      await _rollController.forward(from: 0);
    } on Object {
      return;
    }
    if (!mounted) {
      return;
    }
    widget.onRoll();
    setState(() => _rolling = false);
  }

  int? get _displayValue {
    if (_rolling) {
      return (_tick % 6) + 1;
    }
    return widget.roll?.value;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final roll = widget.roll;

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
                Transform.rotate(
                  angle: _rolling
                      ? (1 - _rollController.value) * math.pi * 2
                      : 0,
                  child: _DieFace(value: _displayValue),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton.tonal(
                    key: const Key('dice-roll-button'),
                    onPressed: _rolling ? null : _roll,
                    child: Text(_rolling ? l10n.diceRolling : l10n.diceRoll),
                  ),
                ),
              ],
            ),
          ] else ...<Widget>[
            Row(
              children: <Widget>[
                _DieFace(value: roll.value),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    l10n.diceDayNumber(roll.value),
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
                color: context.appColors.muted,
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
          color: context.appColors.softSurface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: context.appColors.border, width: 1.5),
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
        color: context.appColors.softSurface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: context.appColors.border),
      ),
      child: child,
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
          color: context.appColors.border,
          borderRadius: BorderRadius.circular(999),
        ),
      ),
    );
  }
}
