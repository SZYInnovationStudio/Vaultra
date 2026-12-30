part of '../main.dart';

class _WelcomePage extends StatelessWidget {
  const _WelcomePage({required this.state});

  final GlobalState state;

  @override
  Widget build(BuildContext context) {
    final s = context.l, cs = context.colorScheme;
    void select(int step) => context.attempt(() => state.advanceSetup(step));
    return Surface(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: SafeArea(
        child: LayoutBuilder(
          builder: (c, box) {
            final compact = box.maxHeight < 580;
            final scale = MediaQuery.textScalerOf(c).scale(16) / 16;
            final artHeight = (box.maxHeight * .28 / math.max(1, scale)).clamp(
              80.0,
              176.0,
            );
            final intro = Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ExcludeSemantics(
                  child: SizedBox(
                    height: artHeight,
                    child: FittedBox(child: _WelcomeIllustration(colors: cs)),
                  ),
                ),
                SizedBox(height: compact ? 16 : 28),
                Semantics(
                  header: true,
                  child: Text(
                    s.welcomeTitle,
                    textAlign: TextAlign.center,
                    style: AppTextStyle.largeTitle.of(c, emphasized: true),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  s.welcomeIntro,
                  textAlign: TextAlign.center,
                  style: AppTextStyle.callout
                      .of(c)
                      .copyWith(color: cs.onSurfaceVariant, height: 1.55),
                ),

                SizedBox(height: compact ? 20 : 40),
              ],
            );
            final actions = ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 286),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  FilledButton(
                    key: const ValueKey('startSetup'),
                    onPressed: () => select(0),
                    child: Text(s.startSetup),
                  ),
                  const SizedBox(height: 6),
                  TextButton(
                    key: const ValueKey('skipWelcome'),
                    onPressed: () => select(GlobalState.setupComplete),
                    child: Text(s.skipWelcome),
                  ),
                ],
              ),
            );
            // Keep both actions reachable even if large text needs scrolling.
            final short = box.maxHeight < 220 * math.max(1, scale);
            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 452),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 26,
                    vertical: compact ? 12 : 20,
                  ),
                  child: short
                      ? SingleChildScrollView(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [intro, actions],
                          ),
                        )
                      : Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Flexible(
                              child: SingleChildScrollView(child: intro),
                            ),
                            actions,
                          ],
                        ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

// A decorative token, drawn with the active palette and no account data.
class _WelcomeIllustration extends StatelessWidget {
  const _WelcomeIllustration({required this.colors});
  final ColorScheme colors;

  @override
  Widget build(BuildContext c) {
    final cs = colors;
    return SizedBox(
      width: 268,
      height: 164,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Transform.translate(
            offset: const Offset(-8, -6),
            child: Transform.rotate(
              angle: -.17,
              child: Container(
                width: 168,
                height: 108,
                decoration: BoxDecoration(
                  color: cs.primary.withValues(alpha: .18),
                  borderRadius: BorderRadius.circular(25),
                ),
              ),
            ),
          ),
          Transform.rotate(
            angle: .065,
            child: Container(
              width: 176,
              height: 110,
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 20),
              decoration: BoxDecoration(
                color: cs.primary,
                borderRadius: BorderRadius.circular(25),
                boxShadow: [
                  BoxShadow(
                    color: cs.primary.withValues(alpha: .19),
                    blurRadius: 24,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      GlyphIcon(_shield, size: 28, color: cs.onPrimary),
                      _space,
                      Container(
                        width: 54,
                        height: 6,
                        decoration: BoxDecoration(
                          color: cs.onPrimary.withValues(alpha: .55),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      for (var i = 0; i < 6; i++) ...[
                        if (i == 3) const SizedBox(width: 5),
                        Container(
                          width: 12,
                          height: 12,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: cs.onPrimary,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            right: 23,
            top: 10,
            child: Container(
              width: 58,
              height: 58,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: cs.surfaceContainerLowest,
                boxShadow: [
                  BoxShadow(
                    color: cs.primary.withValues(alpha: .16),
                    blurRadius: 14,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Center(
                child: GlyphIcon(_clock, size: 34, color: cs.primary),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
