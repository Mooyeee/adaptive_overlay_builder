import 'dart:math' as math;
import 'dart:ui';

import 'package:adaptive_overlay_builder/adaptive_overlay_builder.dart';
import 'package:flutter/material.dart';

void main() {
  runApp(const ExampleApp());
}

/// Root of the example application.
class ExampleApp extends StatefulWidget {
  /// Creates the example application.
  const ExampleApp({super.key});

  @override
  State<ExampleApp> createState() => _ExampleAppState();
}

class _ExampleAppState extends State<ExampleApp> {
  static const _seed = Color.fromARGB(255, 127, 255, 189);

  ThemeMode _themeMode = ThemeMode.system;

  void _toggleTheme() {
    final brightness = switch (_themeMode) {
      ThemeMode.dark => Brightness.dark,
      ThemeMode.light => Brightness.light,
      ThemeMode.system =>
        WidgetsBinding.instance.platformDispatcher.platformBrightness,
    };

    setState(() {
      _themeMode =
          brightness == Brightness.dark ? ThemeMode.light : ThemeMode.dark;
    });
  }

  ThemeData _theme(Brightness brightness) {
    final colors = ColorScheme.fromSeed(
      seedColor: _seed,
      brightness: brightness,
    );

    return ThemeData(
      colorScheme: colors,
      scaffoldBackgroundColor: colors.surfaceContainerLowest,
      appBarTheme: AppBarTheme(
        backgroundColor: colors.surfaceContainerLowest,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      dividerTheme: DividerThemeData(color: colors.outlineVariant),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Adaptive Overlay Builder',
      debugShowCheckedModeBanner: false,
      theme: _theme(Brightness.light),
      darkTheme: _theme(Brightness.dark),
      themeMode: _themeMode,
      home: _DemoHomePage(onToggleTheme: _toggleTheme),
    );
  }
}

class _DemoHomePage extends StatelessWidget {
  const _DemoHomePage({required this.onToggleTheme});

  final VoidCallback onToggleTheme;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 20,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const _BrandMark(),
            const SizedBox(width: 10),
            Flexible(
              child: Text(
                'Adaptive Overlay Builder',
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.2,
                ),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Toggle theme',
            onPressed: onToggleTheme,
            icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          return Stack(
            children: [
              Positioned.fill(child: const _DemoContent()),
              _DraggableAnchor(bounds: constraints.biggest),
            ],
          );
        },
      ),
    );
  }
}

class _BrandMark extends StatelessWidget {
  const _BrandMark();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      width: 30,
      height: 30,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [colors.primary, colors.tertiary],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(9),
      ),
      child: Icon(Icons.layers_rounded, size: 18, color: colors.onPrimary),
    );
  }
}

class _DemoContent extends StatelessWidget {
  const _DemoContent();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 140),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1180),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const _Hero(),
                const SizedBox(height: 16),
                const _TryBanner(),
                const SizedBox(height: 24),
                _DemoGrid(
                  children: [
                    _DemoCard(
                      icon: Icons.menu_open_rounded,
                      accent: colors.primary,
                      title: 'Scrollable menu',
                      description:
                          'position.availableHeight limits the menu to the '
                          'space below the anchor. The list scrolls instead '
                          'of overflowing, and the page stays scrollable '
                          'behind it.',
                      child: const _MenuDemo(),
                    ),
                    _DemoCard(
                      icon: Icons.travel_explore_rounded,
                      accent: colors.tertiary,
                      title: 'Search suggestions',
                      description:
                          'A searchable city picker anchored to a button. The '
                          'list filters live and the overlay rebuilds while '
                          'you type.',
                      child: const _CitySearchDemo(),
                    ),
                    _DemoCard(
                      icon: Icons.account_circle_outlined,
                      accent: const Color(0xFF7C3AED),
                      title: 'Profile popover',
                      description:
                          'A richer card with a blurred backdrop behind it. '
                          'Tap anywhere outside to dismiss it.',
                      child: const _ProfileDemo(),
                    ),
                    _DemoCard(
                      icon: Icons.emoji_emotions_outlined,
                      accent: colors.error,
                      title: 'Reactions',
                      description: 'A horizontal overlay with a stadium-shaped '
                          'surface. It opens to the side and flips when the '
                          'space runs out.',
                      child: const _ReactionsDemo(),
                    ),
                    _DemoCard(
                      icon: Icons.devices_rounded,
                      accent: const Color(0xFF2563EB),
                      title: 'Responsive alignment',
                      description:
                          'Below 700 px the overlay prefers bottomCenter, '
                          'above it prefers rightCenter.',
                      child: const _ResponsiveDemo(),
                    ),
                    _DemoCard(
                      icon: Icons.layers_outlined,
                      accent: const Color(0xFFD97706),
                      title: 'Overlap mode',
                      description:
                          'OverlayAnchorMode.overlap makes the panel start '
                          'from the anchor center instead of its outer edge.',
                      child: const _OverlapDemo(),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _DemoCard(
                  icon: Icons.explore_outlined,
                  accent: colors.tertiary,
                  title: 'Every direction',
                  description:
                      'Four buttons with different preferred sides. The card '
                      'is centered so each direction has room around it.',
                  child: const Center(child: _DirectionsDemo()),
                ),
                const SizedBox(height: 16),
                _DemoCard(
                  icon: Icons.open_with_rounded,
                  accent: colors.secondary,
                  title: 'Screen edges',
                  description:
                      'Same anchor, two policies. Open the overlay, then '
                      'scroll the page: Follow keeps it glued to the anchor '
                      'even outside the screen, Clamp stops it at the screen '
                      'edge. The two axes can be configured independently.',
                  child: const _OverflowDemo(),
                ),
                const SizedBox(height: 28),
                Center(
                  child: Text(
                    'adaptive_overlay_builder · v0.3.1',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [colors.primary, colors.tertiary],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: colors.primary.withAlpha(46),
            blurRadius: 34,
            offset: const Offset(0, 18),
          ),
        ],
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final content = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.auto_awesome,
                    size: 15,
                    color: colors.onPrimary,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'FLUTTER PACKAGE',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: colors.onPrimary,
                      letterSpacing: 2,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                'Overlays that\nknow where to go.',
                style: theme.textTheme.headlineMedium?.copyWith(
                  color: colors.onPrimary,
                  fontWeight: FontWeight.w800,
                  height: 1.08,
                  letterSpacing: -0.8,
                ),
              ),
              const SizedBox(height: 12),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: Text(
                  'Measure the content, flip when there is no room and follow '
                  'or clamp at the screen edges. The surface shadow follows '
                  'the reveal, without ever being cut off.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.onPrimary.withAlpha(220),
                    height: 1.5,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: const [
                  _FeatureChip(
                    icon: Icons.straighten_rounded,
                    label: '12 alignments',
                  ),
                  _FeatureChip(
                    icon: Icons.flip_rounded,
                    label: 'Auto flip',
                  ),
                  _FeatureChip(
                    icon: Icons.auto_awesome,
                    label: 'Shadow-aware',
                  ),
                ],
              ),
            ],
          );

          if (constraints.maxWidth < 700) return content;

          return Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(child: content),
              const SizedBox(width: 24),
              const _HeroPreview(),
            ],
          );
        },
      ),
    );
  }
}

class _FeatureChip extends StatelessWidget {
  const _FeatureChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: colors.onPrimary.withAlpha(30),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: colors.onPrimary),
          const SizedBox(width: 6),
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: colors.onPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroPreview extends StatelessWidget {
  const _HeroPreview();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return SizedBox(
      width: 240,
      height: 176,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: 0,
            bottom: 10,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: colors.outlineVariant),
                boxShadow: [
                  BoxShadow(
                    color: colors.shadow.withAlpha(32),
                    blurRadius: 16,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.crop_square_rounded,
                    size: 14,
                    color: colors.primary,
                  ),
                  const SizedBox(width: 7),
                  Text(
                    'Anchor',
                    style: theme.textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            right: 0,
            top: 0,
            child: Container(
              width: 178,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: colors.outlineVariant),
                boxShadow: [
                  BoxShadow(
                    color: colors.shadow.withAlpha(44),
                    blurRadius: 26,
                    offset: const Offset(0, 14),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      _Dot(color: colors.primary),
                      const SizedBox(width: 6),
                      _Dot(color: colors.secondary),
                      const SizedBox(width: 6),
                      _Dot(color: colors.tertiary),
                      const Spacer(),
                      Icon(
                        Icons.more_horiz,
                        size: 14,
                        color: colors.onSurfaceVariant,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _Line(width: 112, color: colors.primary),
                  const SizedBox(height: 7),
                  _Line(width: 92, color: colors.outlineVariant),
                  const SizedBox(height: 7),
                  _Line(width: 120, color: colors.outlineVariant),
                  const SizedBox(height: 12),
                  Align(
                    alignment: Alignment.centerRight,
                    child: Container(
                      width: 52,
                      height: 20,
                      decoration: BoxDecoration(
                        color: colors.primaryContainer,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            right: 12,
            bottom: 34,
            child: Container(
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                color: colors.primary,
                shape: BoxShape.circle,
                border: Border.all(color: colors.surface, width: 2),
              ),
              child: Icon(
                Icons.flip_rounded,
                size: 12,
                color: colors.onPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 7,
      height: 7,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line({required this.width, required this.color});

  final double width;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: 5,
      decoration: BoxDecoration(
        color: color.withAlpha(120),
        borderRadius: BorderRadius.circular(3),
      ),
    );
  }
}

class _TryBanner extends StatelessWidget {
  const _TryBanner();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: colors.primaryContainer,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              Icons.pan_tool_alt_outlined,
              color: colors.onPrimaryContainer,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Try the draggable anchor',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Drag the "Drag me" button anywhere, then tap it. The '
                  'overlay flips and clamps around the new position.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DemoGrid extends StatelessWidget {
  const _DemoGrid({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final columns = width >= 1000 ? 3 : (width >= 680 ? 2 : 1);
        const gap = 16.0;
        final cardWidth = (width - gap * (columns - 1)) / columns;

        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final child in children)
              SizedBox(width: cardWidth, child: child),
          ],
        );
      },
    );
  }
}

class _DemoCard extends StatelessWidget {
  const _DemoCard({
    required this.icon,
    required this.accent,
    required this.title,
    required this.description,
    required this.child,
  });

  final IconData icon;
  final Color accent;
  final String title;
  final String description;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: colors.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: colors.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: accent.withAlpha(26),
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Icon(icon, color: accent, size: 21),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              description,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 18),
            child,
          ],
        ),
      ),
    );
  }
}

class _MenuDemo extends StatefulWidget {
  const _MenuDemo();

  @override
  State<_MenuDemo> createState() => _MenuDemoState();
}

class _MenuDemoState extends State<_MenuDemo> {
  static const _items = <(IconData, String, String?)>[
    (Icons.dashboard_outlined, 'Dashboard', '⌘1'),
    (Icons.inbox_outlined, 'Inbox', '12'),
    (Icons.calendar_today_outlined, 'Calendar', '⌘2'),
    (Icons.folder_outlined, 'Projects', null),
    (Icons.group_outlined, 'Team', null),
    (Icons.insights_outlined, 'Analytics', null),
    (Icons.extension_outlined, 'Integrations', null),
    (Icons.credit_card_outlined, 'Billing', null),
    (Icons.settings_outlined, 'Settings', '⌘,'),
    (Icons.help_outline, 'Help & support', null),
    (Icons.dark_mode_outlined, 'Appearance', null),
    (Icons.logout, 'Sign out', null),
  ];

  String _selected = 'Open workspace menu';

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return AdaptiveOverlayBuilder(
      alignment: OverlayAlignment.bottomEnd,
      maintainAlignment: false,
      screenPadding: 12,
      surfaceBuilder: (context, child, reveal) => _surface(
        context,
        reveal: reveal,
        elevation: 14,
        color: colors.surfaceContainerHigh,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: child,
      ),
      overflowBehavior: OverlayOverflowBehavior.clamp,
      child: (controller) => FilledButton.tonalIcon(
        onPressed: controller.toggle,
        icon: const Icon(Icons.grid_view_rounded),
        label: Text(_selected, overflow: TextOverflow.ellipsis),
      ),
      overlay: (context, controller, position) {
        final height = (position?.availableHeight ?? 380).clamp(
          200.0,
          380.0,
        );

        return SizedBox(
          width: 280,
          height: height,
          child: ListView(
            padding: const EdgeInsets.symmetric(vertical: 8),
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 6),
                child: Text(
                  'WORKSPACE',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        letterSpacing: 1.2,
                        fontWeight: FontWeight.w700,
                        color: colors.onSurfaceVariant,
                      ),
                ),
              ),
              for (final (icon, label, shortcut) in _items)
                ListTile(
                  dense: true,
                  leading: Icon(icon, size: 20),
                  title: Text(label),
                  trailing: shortcut == null
                      ? null
                      : Text(
                          shortcut,
                          style: Theme.of(context)
                              .textTheme
                              .labelSmall
                              ?.copyWith(color: colors.onSurfaceVariant),
                        ),
                  onTap: () {
                    setState(() => _selected = label);
                    controller.close();
                  },
                ),
            ],
          ),
        );
      },
    );
  }
}

class _CitySearchDemo extends StatefulWidget {
  const _CitySearchDemo();

  @override
  State<_CitySearchDemo> createState() => _CitySearchDemoState();
}

class _CitySearchDemoState extends State<_CitySearchDemo> {
  static const _cities = <String>[
    'Amsterdam',
    'Barcelona',
    'Berlin',
    'Bologna',
    'Bucharest',
    'Copenhagen',
    'Dublin',
    'Florence',
    'Lisbon',
    'London',
    'Madrid',
    'Milan',
    'Munich',
    'Oslo',
    'Paris',
    'Prague',
    'Rome',
    'Stockholm',
    'Vienna',
    'Zurich',
  ];

  final _search = TextEditingController();
  String _query = '';
  String? _selected;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final filtered = _cities
        .where((city) => city.toLowerCase().contains(_query.toLowerCase()))
        .toList();

    return AdaptiveOverlayBuilder(
      alignment: OverlayAlignment.bottomStart,
      screenPadding: 12,
      surfaceBuilder: (context, child, reveal) => _surface(
        context,
        reveal: reveal,
        elevation: 14,
        color: colors.surfaceContainerHigh,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: child,
      ),
      child: (controller) => OutlinedButton.icon(
        onPressed: () {
          _search.clear();
          setState(() => _query = '');
          controller.toggle();
        },
        icon: const Icon(Icons.flight_takeoff_rounded),
        label: Text(_selected ?? 'Choose a city'),
      ),
      overlay: (context, controller, position) {
        final maxHeight = (position?.availableHeight ?? 370).clamp(
          160.0,
          370.0,
        );

        return SizedBox(
          width: 300,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: maxHeight),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
                  child: TextField(
                    controller: _search,
                    autofocus: true,
                    onChanged: (value) => setState(() => _query = value),
                    decoration: InputDecoration(
                      isDense: true,
                      hintText: 'Search a city',
                      prefixIcon: const Icon(Icons.search_rounded, size: 20),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
                const Divider(height: 1),
                if (filtered.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      'No cities found',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  )
                else
                  Flexible(
                    child: ListView.builder(
                      shrinkWrap: true,
                      padding: const EdgeInsets.only(bottom: 8),
                      itemCount: filtered.length,
                      itemBuilder: (context, index) {
                        final city = filtered[index];

                        return ListTile(
                          dense: true,
                          leading: const Icon(
                            Icons.location_city_outlined,
                            size: 20,
                          ),
                          title: Text(city),
                          onTap: () {
                            setState(() => _selected = city);
                            controller.close();
                          },
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ProfileDemo extends StatelessWidget {
  const _ProfileDemo();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return AdaptiveOverlayBuilder(
      alignment: OverlayAlignment.bottomStart,
      screenPadding: 16,
      backdropFilter: (progress) => ImageFilter.blur(
        sigmaX: 7 * progress,
        sigmaY: 7 * progress,
      ),
      surfaceBuilder: (context, child, reveal) => _surface(
        context,
        reveal: reveal,
        elevation: 18,
        color: colors.surfaceContainerHigh,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: child,
      ),
      child: (controller) => Tooltip(
        message: 'Open profile',
        child: InkWell(
          onTap: controller.toggle,
          customBorder: const CircleBorder(),
          child: CircleAvatar(
            radius: 24,
            backgroundColor: colors.primaryContainer,
            foregroundColor: colors.onPrimaryContainer,
            child: const Text('MK'),
          ),
        ),
      ),
      overlay: (context, controller, position) => SizedBox(
        width: 300,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [colors.primaryContainer, colors.tertiaryContainer],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(20),
                ),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 25,
                    backgroundColor: colors.surface,
                    foregroundColor: colors.primary,
                    child: Text(
                      'MK',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: colors.primary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Mooyee Kwoaye',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: colors.onPrimaryContainer,
                          ),
                        ),
                        Text(
                          'Flutter developer',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.onPrimaryContainer.withAlpha(200),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Row(
                    children: [
                      _Stat(label: 'Projects', value: '24'),
                      _StatDivider(color: colors.outlineVariant),
                      _Stat(label: 'Followers', value: '1.2k'),
                      _StatDivider(color: colors.outlineVariant),
                      _Stat(label: 'On time', value: '98%'),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: controller.close,
                          icon: const Icon(Icons.chat_bubble_outline, size: 18),
                          label: const Text('Message'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      OutlinedButton(
                        onPressed: controller.close,
                        child: const Text('Follow'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatDivider extends StatelessWidget {
  const _StatDivider({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(width: 1, height: 30, color: color);
  }
}

class _ReactionsDemo extends StatefulWidget {
  const _ReactionsDemo();

  @override
  State<_ReactionsDemo> createState() => _ReactionsDemoState();
}

class _ReactionsDemoState extends State<_ReactionsDemo> {
  static const _reactions = <(IconData, String, Color)>[
    (Icons.favorite_rounded, 'Love', Color(0xFFEC4899)),
    (Icons.thumb_up_rounded, 'Like', Color(0xFF3B82F6)),
    (Icons.celebration_rounded, 'Celebrate', Color(0xFFF59E0B)),
    (Icons.local_fire_department_rounded, 'Fire', Color(0xFFEA580C)),
    (Icons.sentiment_very_satisfied_rounded, 'Smile', Color(0xFF10B981)),
  ];

  String? _reaction;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return AdaptiveOverlayBuilder(
      alignment: OverlayAlignment.rightCenter,
      screenPadding: 12,
      surfaceBuilder: (context, child, reveal) => _surface(
        context,
        reveal: reveal,
        elevation: 10,
        color: colors.surfaceContainerHigh,
        shape: const StadiumBorder(),
        child: child,
      ),
      child: (controller) => FilledButton.tonalIcon(
        onPressed: controller.toggle,
        icon: Icon(
          _reaction == null
              ? Icons.emoji_emotions_outlined
              : Icons.emoji_emotions_rounded,
        ),
        label: Text(_reaction ?? 'React'),
      ),
      overlay: (context, controller, position) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final (icon, label, color) in _reactions)
              IconButton(
                tooltip: label,
                onPressed: () {
                  setState(() => _reaction = label);
                  controller.close();
                },
                icon: Icon(icon, color: color),
              ),
          ],
        ),
      ),
    );
  }
}

class _ResponsiveDemo extends StatelessWidget {
  const _ResponsiveDemo();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isWide = MediaQuery.sizeOf(context).width >= 700;

    return AdaptiveOverlayBuilder(
      alignment:
          isWide ? OverlayAlignment.rightCenter : OverlayAlignment.bottomCenter,
      screenPadding: 12,
      surfaceBuilder: (context, child, reveal) => _surface(
        context,
        reveal: reveal,
        elevation: 14,
        color: colors.surfaceContainerHigh,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: child,
      ),
      child: (controller) => FilledButton.tonalIcon(
        onPressed: controller.toggle,
        icon: const Icon(Icons.devices_rounded),
        label: Text(isWide ? 'Open beside' : 'Open below'),
      ),
      overlay: (context, controller, position) => SizedBox(
        width: 280,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Responsive alignment',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 6),
              Text(
                isWide
                    ? 'The window is wide, so the overlay prefers rightCenter.'
                    : 'The window is narrow, so the overlay prefers '
                        'bottomCenter.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 8),
              Text(
                'Resolved: ${position?.alignment.name ?? 'measuring...'}',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DirectionsDemo extends StatefulWidget {
  const _DirectionsDemo();

  @override
  State<_DirectionsDemo> createState() => _DirectionsDemoState();
}

class _DirectionsDemoState extends State<_DirectionsDemo> {
  final _controllers = <OverlayAlignment, OverlayController>{};

  void _openAll() {
    for (final controller in _controllers.values) {
      controller.open();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 56),
        _DirectionButton(
          alignment: OverlayAlignment.topCenter,
          icon: Icons.north_rounded,
          label: 'Top',
          onController: (controller) =>
              _controllers[OverlayAlignment.topCenter] = controller,
        ),
        const SizedBox(height: 14),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _DirectionButton(
              alignment: OverlayAlignment.leftCenter,
              icon: Icons.west_rounded,
              label: 'Left',
              onController: (controller) =>
                  _controllers[OverlayAlignment.leftCenter] = controller,
            ),
            const SizedBox(width: 160),
            _DirectionButton(
              alignment: OverlayAlignment.rightCenter,
              icon: Icons.east_rounded,
              label: 'Right',
              onController: (controller) =>
                  _controllers[OverlayAlignment.rightCenter] = controller,
            ),
          ],
        ),
        const SizedBox(height: 14),
        _DirectionButton(
          alignment: OverlayAlignment.bottomCenter,
          icon: Icons.south_rounded,
          label: 'Bottom',
          onController: (controller) =>
              _controllers[OverlayAlignment.bottomCenter] = controller,
        ),
        const SizedBox(height: 56),
        FilledButton.tonalIcon(
          onPressed: _openAll,
          icon: const Icon(Icons.open_in_new_rounded, size: 18),
          label: const Text('Open all four'),
        ),
      ],
    );
  }
}

enum _OverflowChoice { follow, clamp }

class _OverflowDemo extends StatefulWidget {
  const _OverflowDemo();

  @override
  State<_OverflowDemo> createState() => _OverflowDemoState();
}

class _OverflowDemoState extends State<_OverflowDemo> {
  _OverflowChoice _choice = _OverflowChoice.follow;

  OverlayOverflowBehavior get _behavior => switch (_choice) {
        _OverflowChoice.follow => OverlayOverflowBehavior.follow,
        _OverflowChoice.clamp => OverlayOverflowBehavior.clamp,
      };

  String get _behaviorLabel => switch (_choice) {
        _OverflowChoice.follow => 'Follow both axes',
        _OverflowChoice.clamp => 'Clamp both axes',
      };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AdaptiveOverlayBuilder(
          alignment: OverlayAlignment.bottomCenter,
          overflowBehavior: _behavior,
          screenPadding: 12,
          surfaceBuilder: (context, child, reveal) => _surface(
            context,
            reveal: reveal,
            elevation: 14,
            color: colors.secondaryContainer,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: child,
          ),
          child: (controller) => SizedBox(
            width: 190,
            child: OutlinedButton.icon(
              onPressed: controller.toggle,
              icon: const Icon(Icons.open_in_full_rounded, size: 16),
              label: const Text('Open and scroll'),
            ),
          ),
          overlay: (context, controller, position) => Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 6, 10),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.swap_vert_rounded,
                  size: 18,
                  color: colors.onSecondaryContainer,
                ),
                const SizedBox(width: 8),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _behaviorLabel,
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: colors.onSecondaryContainer,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      'Now scroll the page',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSecondaryContainer,
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 6),
                IconButton(
                  tooltip: 'Close',
                  onPressed: controller.close,
                  icon: const Icon(Icons.close_rounded, size: 18),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        Text(
          'Open the overlay, then scroll the page. Follow keeps it glued to the '
          'anchor even off-screen; Clamp stops it at the screen edge.',
          textAlign: TextAlign.center,
          style: theme.textTheme.bodySmall?.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 6,
          runSpacing: 4,
          alignment: WrapAlignment.center,
          children: [
            for (final (choice, label) in const [
              (_OverflowChoice.follow, 'Follow (default)'),
              (_OverflowChoice.clamp, 'Clamp'),
            ])
              ChoiceChip(
                label: Text(label, style: theme.textTheme.labelSmall),
                selected: _choice == choice,
                visualDensity: VisualDensity.compact,
                onSelected: (_) => setState(() => _choice = choice),
              ),
          ],
        ),
      ],
    );
  }
}

class _DirectionButton extends StatelessWidget {
  const _DirectionButton({
    required this.alignment,
    required this.icon,
    required this.label,
    required this.onController,
  });

  final OverlayAlignment alignment;
  final IconData icon;
  final String label;
  final ValueChanged<OverlayController> onController;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return AdaptiveOverlayBuilder(
      alignment: alignment,
      screenPadding: 12,
      surfaceBuilder: (context, child, reveal) => _surface(
        context,
        reveal: reveal,
        elevation: 8,
        color: colors.secondaryContainer,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: child,
      ),
      child: (controller) {
        onController(controller);

        return SizedBox(
          width: 128,
          child: OutlinedButton.icon(
            onPressed: controller.toggle,
            icon: Icon(icon, size: 16),
            label: Text(label),
          ),
        );
      },
      overlay: (context, controller, position) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: colors.onSecondaryContainer),
            const SizedBox(width: 6),
            Text(
              'Preferred: ${alignment.name}',
              style: TextStyle(color: colors.onSecondaryContainer),
            ),
          ],
        ),
      ),
    );
  }
}

class _OverlapDemo extends StatelessWidget {
  const _OverlapDemo();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return AdaptiveOverlayBuilder(
      alignment: OverlayAlignment.bottomStart,
      anchorMode: OverlayAnchorMode.overlap,
      screenPadding: 12,
      surfaceBuilder: (context, child, reveal) => _surface(
        context,
        reveal: reveal,
        elevation: 12,
        color: colors.primaryContainer,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(6),
            bottom: Radius.circular(18),
          ),
        ),
        child: child,
      ),
      child: (controller) => FilledButton.tonalIcon(
        onPressed: controller.toggle,
        icon: const Icon(Icons.layers_outlined),
        label: const Text('Overlapping panel'),
      ),
      overlay: (context, controller, position) => SizedBox(
        width: 270,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Overlap',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: colors.onPrimaryContainer,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'The panel is attached to the anchor center, so it starts on '
                'top of the button instead of below it.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.onPrimaryContainer,
                ),
              ),
              const SizedBox(height: 10),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: controller.close,
                  child: const Text('Close'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DraggableAnchor extends StatefulWidget {
  const _DraggableAnchor({required this.bounds});

  final Size bounds;

  @override
  State<_DraggableAnchor> createState() => _DraggableAnchorState();
}

class _DraggableAnchorState extends State<_DraggableAnchor> {
  static const _buttonSize = Size(150, 54);
  static const _margin = 16.0;

  Offset? _position;
  bool _dragging = false;
  OverlayAlignment _preferred = OverlayAlignment.bottomEnd;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final maxX = math.max(
      _margin,
      widget.bounds.width - _buttonSize.width - _margin,
    );
    final maxY = math.max(
      _margin,
      widget.bounds.height - _buttonSize.height - _margin - bottomInset,
    );
    final anchorPosition = Offset(
      (_position?.dx ?? maxX).clamp(_margin, maxX).toDouble(),
      (_position?.dy ?? maxY).clamp(_margin, maxY).toDouble(),
    );

    return Positioned(
      left: anchorPosition.dx,
      top: anchorPosition.dy,
      child: MouseRegion(
        cursor:
            _dragging ? SystemMouseCursors.grabbing : SystemMouseCursors.grab,
        child: GestureDetector(
          onPanStart: (_) => setState(() => _dragging = true),
          onPanEnd: (_) => setState(() => _dragging = false),
          onPanCancel: () => setState(() => _dragging = false),
          onPanUpdate: (details) {
            setState(() {
              _position = Offset(
                (anchorPosition.dx + details.delta.dx)
                    .clamp(_margin, maxX)
                    .toDouble(),
                (anchorPosition.dy + details.delta.dy)
                    .clamp(_margin, maxY)
                    .toDouble(),
              );
            });
          },
          child: AnimatedScale(
            scale: _dragging ? 1.06 : 1,
            duration: const Duration(milliseconds: 140),
            curve: Curves.easeOut,
            child: AdaptiveOverlayBuilder(
                alignment: _preferred,
                // This demo is about flipping and clamping.
                overflowBehavior: OverlayOverflowBehavior.clamp,
                screenPadding: 12,
                surfaceBuilder: (context, child, reveal) => _surface(
                      context,
                      reveal: reveal,
                      elevation: 18,
                      color: colors.surfaceContainerHigh,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                        side: BorderSide(
                          color:
                              reveal.growsUp ? colors.tertiary : colors.primary,
                          width: 2,
                        ),
                      ),
                      child: child,
                    ),
                child: (controller) => Tooltip(
                      message: 'Drag me anywhere, then tap to open',
                      child: Material(
                        color: colors.primary,
                        elevation: 10,
                        borderRadius: BorderRadius.circular(28),
                        child: InkWell(
                          onTap: controller.toggle,
                          borderRadius: BorderRadius.circular(28),
                          child: SizedBox(
                            width: _buttonSize.width,
                            height: _buttonSize.height,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.drag_indicator_rounded,
                                  color: colors.onPrimary,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  'Drag me',
                                  style: TextStyle(
                                    color: colors.onPrimary,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                overlay: (context, controller, overlayPosition) => SizedBox(
                      width: 300,
                      height: 320,
                      child: ListView(
                        padding: EdgeInsets.zero,
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 14, 8, 10),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Drag & flip',
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleSmall
                                            ?.copyWith(
                                                fontWeight: FontWeight.w700),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        'Resolved: '
                                        '${overlayPosition?.alignment.name ?? 'measuring...'}',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall,
                                      ),
                                      Text(
                                        'Space: '
                                        '${overlayPosition?.availableHeight.toStringAsFixed(0) ?? '...'}',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall,
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        'Preferred',
                                        style: Theme.of(context)
                                            .textTheme
                                            .labelSmall,
                                      ),
                                      const SizedBox(height: 6),
                                      Wrap(
                                        spacing: 6,
                                        runSpacing: 2,
                                        children: [
                                          for (final (alignment, label)
                                              in const [
                                            (
                                              OverlayAlignment.bottomEnd,
                                              'bottomEnd',
                                            ),
                                            (
                                              OverlayAlignment.topStart,
                                              'topStart'
                                            ),
                                            (
                                              OverlayAlignment.leftCenter,
                                              'leftCenter',
                                            ),
                                            (
                                              OverlayAlignment.rightCenter,
                                              'rightCenter',
                                            ),
                                          ])
                                            ChoiceChip(
                                              label: Text(
                                                label,
                                                style: Theme.of(
                                                  context,
                                                ).textTheme.labelSmall,
                                              ),
                                              selected: _preferred == alignment,
                                              visualDensity:
                                                  VisualDensity.compact,
                                              onSelected: (_) => setState(
                                                () => _preferred = alignment,
                                              ),
                                            ),
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        'Move the anchor to:',
                                        style: Theme.of(context)
                                            .textTheme
                                            .labelSmall,
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  tooltip: 'Close',
                                  onPressed: controller.close,
                                  icon:
                                      const Icon(Icons.close_rounded, size: 20),
                                ),
                              ],
                            ),
                          ),
                          const Divider(height: 1),
                          for (final preset in _anchorPresets)
                            ListTile(
                              dense: true,
                              leading: Icon(preset.icon, size: 19),
                              title: Text(preset.label),
                              trailing: const Icon(
                                Icons.chevron_right_rounded,
                                size: 18,
                              ),
                              onTap: () {
                                controller.close();
                                _moveTo(preset.alignment, maxX, maxY);
                              },
                            ),
                        ],
                      ),
                    )),
          ),
        ),
      ),
    );
  }

  void _moveTo(Alignment alignment, double maxX, double maxY) {
    setState(() {
      _position = Offset(
        _margin + (alignment.x + 1) / 2 * (maxX - _margin),
        _margin + (alignment.y + 1) / 2 * (maxY - _margin),
      );
    });
  }
}

class _AnchorPreset {
  const _AnchorPreset(this.label, this.icon, this.alignment);

  final String label;
  final IconData icon;
  final Alignment alignment;
}

const _anchorPresets = <_AnchorPreset>[
  _AnchorPreset('Top left', Icons.north_west_rounded, Alignment.topLeft),
  _AnchorPreset('Top center', Icons.north_rounded, Alignment.topCenter),
  _AnchorPreset('Top right', Icons.north_east_rounded, Alignment.topRight),
  _AnchorPreset('Center left', Icons.west_rounded, Alignment.centerLeft),
  _AnchorPreset('Center', Icons.my_location_rounded, Alignment.center),
  _AnchorPreset('Center right', Icons.east_rounded, Alignment.centerRight),
  _AnchorPreset('Bottom left', Icons.south_west_rounded, Alignment.bottomLeft),
  _AnchorPreset(
    'Bottom center',
    Icons.south_rounded,
    Alignment.bottomCenter,
  ),
  _AnchorPreset(
    'Bottom right',
    Icons.south_east_rounded,
    Alignment.bottomRight,
  ),
];

Widget _surface(
  BuildContext context, {
  required OverlayRevealInfo reveal,
  required Widget child,
  double elevation = 12,
  Color? color,
  ShapeBorder shape = const RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(16)),
  ),
  Color? shadowColor,
}) {
  return Material(
    type: MaterialType.transparency,
    child: OverlaySurface(
      reveal: reveal,
      elevation: elevation,
      color: color,
      shape: shape,
      shadowColor: shadowColor ?? Theme.of(context).shadowColor,
      child: child,
    ),
  );
}
