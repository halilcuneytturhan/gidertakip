import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Alt menüdeki tek öğe.
class AppNavItem {
  const AppNavItem({
    required this.label,
    required this.icon,
    required this.selectedIcon,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
}

/// EmuFit ile aynı alt menü (iOS 26 sekme çubuğu): içeriğin üstünde yüzen
/// buzlu cam kapsül, yalnız ikonlar ve seçili sekmenin arkasında kayan
/// yumuşak gri hap. Sekme adı ekranda yazmaz; erişilebilirlik etiketi olarak
/// kalır. Testler sekmeyi `ValueKey('nav:<ad>')` ile bulur.
class AppNavBar extends StatelessWidget {
  const AppNavBar({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onSelected,
  });

  final List<AppNavItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  static const double _capsuleHeight = 63;
  static const double _inset = 7;
  static const double _bottomGap = 4;
  static const double _maxWidth = 320;
  static const double _sideMargin = 48;

  /// Kapsülün güvenli alanın üstünde kapladığı yükseklik.
  static const double barHeight = _capsuleHeight + _bottomGap;

  /// Camın arkasındaki renkleri canlandırır (iOS "vibrancy").
  static const List<double> _vibrancy = <double>[
    1.4724, -0.4291, -0.0433, 0, 0, //
    -0.1276, 1.1709, -0.0433, 0, 0, //
    -0.1276, -0.4291, 1.5567, 0, 0, //
    0, 0, 0, 1, 0,
  ];

  static Color _foreground(bool dark) =>
      dark ? Colors.white : const Color(0xFF111312);

  static bool _isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  @override
  Widget build(BuildContext context) {
    final dark = _isDark(context);
    final radius = BorderRadius.circular(_capsuleHeight / 2);

    final capsule = DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: [
          // Koyu gölge koyu camı opak gösterir; yalnız açık temada.
          if (!dark)
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 18,
              offset: const Offset(0, 4),
            ),
        ],
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: BackdropFilter(
          filter: ImageFilter.compose(
            outer: const ColorFilter.matrix(_vibrancy),
            inner: ImageFilter.blur(sigmaX: 3.5, sigmaY: 3.5),
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: dark
                  ? const Color(0xFF2C2C30).withValues(alpha: 0.38)
                  : Colors.white.withValues(alpha: 0.42),
              borderRadius: radius,
            ),
            child: CustomPaint(
              foregroundPainter: _GlassRimPainter(dark: dark),
              child: SizedBox(
                height: _capsuleHeight,
                child: Padding(
                  padding: const EdgeInsets.all(_inset),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final itemWidth = constraints.maxWidth / items.length;
                      final pillWidth = itemWidth * 0.97;
                      return Stack(
                        children: [
                          // Seçili sekmenin arkasında kayan gri hap.
                          AnimatedPositioned(
                            duration: const Duration(milliseconds: 340),
                            curve: Curves.easeOutCubic,
                            left:
                                (itemWidth * (selectedIndex + 0.5) -
                                        pillWidth / 2)
                                    .clamp(
                                      0.0,
                                      constraints.maxWidth - pillWidth,
                                    ),
                            top: 0,
                            bottom: 0,
                            width: pillWidth,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: dark
                                    ? Colors.white.withValues(alpha: 0.13)
                                    : Colors.black.withValues(alpha: 0.06),
                                borderRadius: BorderRadius.circular(
                                  (_capsuleHeight - _inset * 2) / 2,
                                ),
                              ),
                            ),
                          ),
                          Row(
                            children: [
                              for (var i = 0; i < items.length; i++)
                                Expanded(
                                  child: _NavItemView(
                                    key: ValueKey('nav:${items[i].label}'),
                                    item: items[i],
                                    selected: i == selectedIndex,
                                    onTap: () {
                                      if (i != selectedIndex) {
                                        HapticFeedback.selectionClick();
                                      }
                                      onSelected(i);
                                    },
                                  ),
                                ),
                            ],
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          _sideMargin,
          0,
          _sideMargin,
          _bottomGap,
        ),
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: _maxWidth),
            child: capsule,
          ),
        ),
      ),
    );
  }
}

class _NavItemView extends StatefulWidget {
  const _NavItemView({
    super.key,
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final AppNavItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  State<_NavItemView> createState() => _NavItemViewState();
}

class _NavItemViewState extends State<_NavItemView>
    with SingleTickerProviderStateMixin {
  // Dokununca ikon hızla içe çöker, sonra hafif taşarak yerine yaylanır.
  late final AnimationController _bounce = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 380),
  );

  late final Animation<double> _scale = TweenSequence<double>([
    TweenSequenceItem(
      tween: Tween(
        begin: 1.0,
        end: 0.8,
      ).chain(CurveTween(curve: Curves.easeOut)),
      weight: 28,
    ),
    TweenSequenceItem(
      tween: Tween(
        begin: 0.8,
        end: 1.0,
      ).chain(CurveTween(curve: Curves.easeOutBack)),
      weight: 72,
    ),
  ]).animate(_bounce);

  @override
  void dispose() {
    _bounce.dispose();
    super.dispose();
  }

  void _handleTap() {
    _bounce.forward(from: 0);
    widget.onTap();
  }

  @override
  Widget build(BuildContext context) {
    final selected = widget.selected;
    return Semantics(
      button: true,
      selected: selected,
      label: widget.item.label,
      onTap: _handleTap,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _handleTap,
        child: Center(
          child: ScaleTransition(
            scale: _scale,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 180),
              child: Icon(
                selected ? widget.item.selectedIcon : widget.item.icon,
                key: ValueKey(selected),
                size: 25,
                color: AppNavBar._foreground(AppNavBar._isDark(context)),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Camın kenarındaki ince parıltı: üstte beyaz, altta hafif gölge.
class _GlassRimPainter extends CustomPainter {
  const _GlassRimPainter({required this.dark});

  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rrect = RRect.fromRectAndRadius(
      rect.deflate(0.5),
      Radius.circular(size.height / 2),
    );
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: dark
            ? [
                Colors.white.withValues(alpha: 0.30),
                Colors.white.withValues(alpha: 0.10),
                Colors.white.withValues(alpha: 0.16),
              ]
            : [
                Colors.white.withValues(alpha: 0.95),
                Colors.black.withValues(alpha: 0.06),
                Colors.black.withValues(alpha: 0.08),
              ],
        stops: const [0, 0.5, 1],
      ).createShader(rect);
    canvas.drawRRect(rrect, paint);
  }

  @override
  bool shouldRepaint(_GlassRimPainter old) => old.dark != dark;
}
