<p align="center">
  <img src="https://raw.githubusercontent.com/Mooyeee/adaptive_overlay_builder/main/assets/readme_header.png" alt="Adaptive Overlay Builder — anchored overlays that measure, flip and follow the anchor" width="100%">
</p>

<p align="center">
  <a href="https://pub.dev/packages/adaptive_overlay_builder"><img src="https://img.shields.io/pub/v/adaptive_overlay_builder.svg" alt="pub package"></a>
  <a href="https://pub.dev/packages/adaptive_overlay_builder/score"><img src="https://img.shields.io/pub/likes/adaptive_overlay_builder" alt="pub likes"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-MIT-7fffbd.svg" alt="MIT license"></a>
  <a href="https://github.com/Mooyeee/adaptive_overlay_builder"><img src="https://img.shields.io/badge/GitHub-Mooyeee-181717?logo=github" alt="GitHub"></a>
  <a href="https://flutter.dev"><img src="https://img.shields.io/badge/Flutter-%E2%89%A53.27-02569B?logo=flutter" alt="Flutter 3.27+"></a>
</p>

<p align="center">
  <b>Anchored overlays that measure their content, flip when there is no room and stay attached while the window changes.</b><br>
  With a surface whose shadow follows the reveal and is never cut off.
</p>

<p align="center">
  <a href="#features">Features</a> ·
  <a href="#screenshots">Screenshots</a> ·
  <a href="#getting-started">Getting started</a> ·
  <a href="#usage">Usage</a> ·
  <a href="#example">Example</a>
</p>

Anchored overlays for Flutter that adapt to the space around them.
`AdaptiveOverlayBuilder` measures its content, flips to the opposite side when
it does not fit and keeps the surface attached to the anchor. It stays inside
the screen on the cross axis, but lets fixed content keep its size and overflow
off-screen along the opening axis. Use it to build dropdown menus, popovers,
autocomplete panels, command palettes and context menus without hard-coding
positions.

## Features

- **12 alignments** — open above, below, left or right, aligned to the start,
  center or end of the anchor.
- **Automatic flipping** — if the preferred side is too small, the overlay
  opens on the larger side.
- **Screen-aware overflow** — the overlay follows its anchor on both axes by
  default, even outside the screen. `overflowBehavior` clamps one or both axes
  to the screen edge when you want it to stop there.
- **Follows the anchor** — placement is resolved during layout from the
  anchor's current paint transform, so the overlay stays attached within the
  same frame while scrolling, animating or moving the anchor. No scroll
  listener, no post-frame lag.
- **Resize aware** — overlays re-measure when the window metrics change, so the
  surface stays on the anchor and clamping uses the new bounds.
- **Shadow-friendly** — the surface is drawn outside the reveal clip, so its
  shadow and elevation follow the growing card and are never cut off.
- **Directional shadow** — the surface shadow is offset towards the reveal
  direction: down for a dropdown opening below the anchor, up for one opening
  above, and sideways for horizontal openings.
- **Scrollable content** — `OverlayPosition.availableHeight` and
  `availableWidth` tell you exactly how much room is left.
- **Smooth reveal** — the content is revealed progressively from the anchor
  edge along the opening axis, with a fade; duration and curve are
  configurable.
- **Included surface** — `OverlaySurface` provides the shape, color and a
  directional shadow; `surfaceBuilder` exposes `OverlayRevealInfo` for fully
  custom surfaces.
- **Backdrop filter** — optional and animated through the opening progress.
- **OverlayPortal-ready** — `Tooltip`, `MenuAnchor` and `DropdownMenu` work
  inside the overlay content, even when the overlay is itself nested in another
  overlay.
- **Outside-tap dismissal** and optional modal blocking
  (`blockOuterInteractions`).
- **RTL aware** — start/end alignments resolve with the text direction.
- **Themed** — the content inherits the anchor's context, including themes,
  `DefaultTextStyle` and `MediaQuery`.

## Screenshots

<p align="center">
  <a href="https://raw.githubusercontent.com/Mooyeee/adaptive_overlay_builder/main/assets/scrollable.jpg"><img src="https://raw.githubusercontent.com/Mooyeee/adaptive_overlay_builder/main/assets/scrollable.jpg" alt="Adaptive Overlay Builder example with the scrollable workspace menu open" width="100%"></a>
</p>
<p align="center"><sub><b>The example app</b> — a scrollable workspace menu anchored to a button.</sub></p>

| Search suggestions | Filtered to one result |
| :---: | :---: |
| [![Search suggestions with the full city list](https://raw.githubusercontent.com/Mooyeee/adaptive_overlay_builder/main/assets/city.jpg)](https://raw.githubusercontent.com/Mooyeee/adaptive_overlay_builder/main/assets/city.jpg) | [![Search filtered to one result](https://raw.githubusercontent.com/Mooyeee/adaptive_overlay_builder/main/assets/city-filtered.jpg)](https://raw.githubusercontent.com/Mooyeee/adaptive_overlay_builder/main/assets/city-filtered.jpg) |
| Live filtering while you type. | The overlay shrinks to the space it needs. |

| Profile popover | Overlap mode |
| :---: | :---: |
| [![Profile popover with blurred backdrop](https://raw.githubusercontent.com/Mooyeee/adaptive_overlay_builder/main/assets/blur.jpg)](https://raw.githubusercontent.com/Mooyeee/adaptive_overlay_builder/main/assets/blur.jpg) | [![Overlap mode panel](https://raw.githubusercontent.com/Mooyeee/adaptive_overlay_builder/main/assets/overlap.jpg)](https://raw.githubusercontent.com/Mooyeee/adaptive_overlay_builder/main/assets/overlap.jpg) |
| Blurred backdrop and rich content. | The surface starts from the anchor center. |

| Draggable anchor | Preferred side changed |
| :---: | :---: |
| [![Draggable anchor with the flip panel open](https://raw.githubusercontent.com/Mooyeee/adaptive_overlay_builder/main/assets/drag.jpg)](https://raw.githubusercontent.com/Mooyeee/adaptive_overlay_builder/main/assets/drag.jpg) | [![Draggable anchor after changing the preferred side](https://raw.githubusercontent.com/Mooyeee/adaptive_overlay_builder/main/assets/drag-realigned.jpg)](https://raw.githubusercontent.com/Mooyeee/adaptive_overlay_builder/main/assets/drag-realigned.jpg) |
| Drag it anywhere, then tap to open. | Change the preferred side while it is open. |

<p align="center">
  <a href="https://raw.githubusercontent.com/Mooyeee/adaptive_overlay_builder/main/assets/directions.jpg"><img src="https://raw.githubusercontent.com/Mooyeee/adaptive_overlay_builder/main/assets/directions.jpg" alt="All four direction overlays open at once" width="100%"></a>
</p>
<p align="center"><sub><b>Every direction</b> — “Open all four” opens every overlay in one frame for a single screenshot.</sub></p>

<p align="center"><sub>Screenshots from the example app in dark mode; the theme toggle also supports light mode.</sub></p>

## Getting started

```sh
flutter pub add adaptive_overlay_builder
```

Requires Flutter 3.27 or newer (Dart 3.6+).

## Usage

```dart
import 'package:adaptive_overlay_builder/adaptive_overlay_builder.dart';
import 'package:flutter/material.dart';

AdaptiveOverlayBuilder(
  alignment: OverlayAlignment.bottomStart,
  surfaceBuilder: (context, child, reveal) => OverlaySurface(
    reveal: reveal,
    elevation: 12,
    color: Theme.of(context).colorScheme.surfaceContainerHigh,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(16)),
    ),
    child: child,
  ),
  child: (controller) => FilledButton.tonal(
    onPressed: controller.toggle,
    child: const Text('Open menu'),
  ),
  overlay: (context, controller, position) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      ListTile(
        title: const Text('Profile'),
        onTap: () {
          controller.close();
          // ...
        },
      ),
      ListTile(
        title: const Text('Settings'),
        onTap: controller.close,
      ),
    ],
  ),
)
```

`child` builds the anchor and receives the controller. `overlay` builds the
content and receives the controller plus the resolved `OverlayPosition`.

The builder wraps the content in an `OverlaySurface`. The surface is transparent
and square by default, so set a `color` and `shape` with `surfaceBuilder` (as
above), or give the content its own background. Don't add another `Material`
with elevation inside, or its shadow will be clipped by the reveal animation.

### Alignments

| Vertical     | Horizontal      |
| ------------ | --------------- |
| `topStart`   | `leftTop`       |
| `topCenter`  | `leftCenter`    |
| `topEnd`     | `leftBottom`    |
| `bottomStart`| `rightTop`      |
| `bottomCenter`| `rightCenter`  |
| `bottomEnd`  | `rightBottom`   |

```dart
AdaptiveOverlayBuilder(
  alignment: OverlayAlignment.rightCenter,
  child: (controller) => IconButton(
    onPressed: controller.toggle,
    icon: const Icon(Icons.more_vert),
  ),
  overlay: (context, controller, position) => const MyPopover(),
)
```

When there is not enough space on the requested side, the overlay flips
automatically (`rightCenter` → `leftCenter`). By default the resolved side is
kept. Set `maintainAlignment: false` to re-evaluate it on every layout: the
overlay flips dynamically while the anchor moves (for example while scrolling)
and flips back when the preferred side has room again.

### Adjacent or overlapping

```dart
AdaptiveOverlayBuilder(
  anchorMode: OverlayAnchorMode.overlap,
  // ...
)
```

`adjacent` (default) places the overlay outside the anchor, touching its edge.
`overlap` attaches it to the anchor center, so it sits on top of the anchor.

### Screen edges

By default the overlay follows the anchor on both axes. When it opens, the
cross axis is clamped inside the screen while the opening axis stays attached
to the anchor and overflows if the content does not fit on that side, so the
overlay never covers its anchor. From there it keeps moving with the anchor and
may leave the screen. Use `overflowBehavior` to also clamp one or both axes to
the screen edge while following:

```dart
// Always stay inside the screen.
overflowBehavior: OverlayOverflowBehavior.clamp,

// Follow the anchor everywhere (the default).
overflowBehavior: OverlayOverflowBehavior.follow,

// Clamp horizontally, follow vertically.
overflowBehavior: const OverlayOverflowBehavior(
  horizontal: OverlayAxisBehavior.clamp,
  vertical: OverlayAxisBehavior.overflow,
),
```

The axes are absolute: they do not change when the overlay flips its opening
direction. `screenPadding` sets the margin kept when clamping.

### Surface and shadows

The surface is drawn **outside** the reveal clip and its size follows the
animation. That's why the shadow grows with the card instead of being cut off
at the revealing edge.

When the surface is inside an overlay, its shadow is also oriented along the
reveal direction: a card revealing downwards casts a shadow that is more
prominent below it, one revealing upwards casts it above, and the same applies
to the left and right. This is automatic for `OverlaySurface`.

The default surface is transparent, square and has elevation 4. Customize it
with `surfaceBuilder`:

```dart
AdaptiveOverlayBuilder(
  surfaceBuilder: (context, child, reveal) => OverlaySurface(
    reveal: reveal,
    elevation: 12,
    color: Theme.of(context).colorScheme.surfaceContainerHigh,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(20)),
    ),
    child: child,
  ),
  // ...
)
```

The third callback argument is an `OverlayRevealInfo` describing the resolved
reveal:

- `alignment`: the alignment actually used, after automatic flipping;
- `direction`: unit vector the overlay grows towards;
- `edge`: the overlay edge attached to the anchor;
- `growsUp`, `growsDown`, `growsLeft`, `growsRight` helpers.

It is useful for custom surfaces too, for example to orient a shadow, an arrow
or a gradient. For a fully custom surface return any widget that sizes itself
to `child`:

```dart
surfaceBuilder: (context, child, reveal) => PhysicalModel(
  color: Colors.white,
  elevation: 10,
  shape: const StadiumBorder(),
  clipBehavior: Clip.antiAlias,
  child: child,
),
```

The surface must not add padding around `child`: the overlay is measured from
the content, so put padding inside the content instead.

The package has no Material dependency. If the content uses Material widgets
(`ListTile`, `TextField`, `InkWell`, ...), wrap the content in a transparent
`Material` inside the `overlay` builder. The content is also built once without
the surface, to measure it, so a `Material` provided only by `surfaceBuilder`
would be missing during that pass. The example app wraps its overlay content in
a transparent `Material`.

Return `child` unchanged to draw no surface:

```dart
surfaceBuilder: (context, child, reveal) => child,
```

In that case the content is still clipped by the reveal, so any shadow painted
by the content itself is clipped with it.

### Using the available space

Long menus and lists should be limited to the space on their side:

```dart
overlay: (context, controller, position) {
  final maxHeight = position?.availableHeight ?? 240.0;

  return ConstrainedBox(
    constraints: BoxConstraints(maxHeight: maxHeight),
    child: ListView(
      shrinkWrap: true,
      children: [/* ... */],
    ),
  );
},
```

`position` is `null` only during the first measurement pass, which is not
visible to the user. The position also exposes `availableWidth`, `size`, the
resolved `alignment`, `isAbove` and the anchor center coordinates
`targetCenterX` / `targetCenterY` (useful to draw an arrow or a caret).

The content is not clamped along the opening axis: a fixed panel keeps its
natural size and may extend off-screen instead of overflowing internally. Use
`availableHeight`/`availableWidth` when you want scrollable content to fit the
remaining space.

If you want a fixed header (for example a search field) and a list that scrolls
only when needed, use a shrink-wrapped `Column`:

```dart
overlay: (context, controller, position) {
  final maxHeight = position?.availableHeight ?? 320.0;

  return SizedBox(
    width: 300,
    child: ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Fixed header, search field, ...
          Flexible(
            child: ListView(
              shrinkWrap: true,
              children: [/* ... */],
            ),
          ),
        ],
      ),
    ),
  );
},
```

The overlay takes only the height it needs, and the list scrolls up to
`availableHeight` when it grows. This is exactly what the resizing city picker
in the example does. Without a constraint, fixed content keeps its natural size
and can extend off-screen instead of being squashed.

### Backdrop filter and animations

```dart
import 'dart:ui';

AdaptiveOverlayBuilder(
  backdropFilter: (progress) => ImageFilter.blur(
    sigmaX: 6 * progress,
    sigmaY: 6 * progress,
  ),
  animationDuration: const Duration(milliseconds: 180),
  animationCurve: Curves.easeOutCubic,
  // ...
)
```

The filter receives the opening progress (0 → 1) and is drawn behind the
overlay content. `dismissOnOutsideTap` controls whether a tap outside closes
the overlay.

`blockOuterInteractions` controls whether the backdrop intercepts gestures.
It defaults to false, so the page behind the overlay can still be scrolled
while the overlay is open; the overlay follows the anchor when the page
scrolls. Set it to true to make the overlay modal.

### Controller

`OverlayController` exposes `open()`, `close()`, `toggle()` and `isOpen`. It is
a `ChangeNotifier`, so the anchor can react to state changes:

```dart
child: (controller) => ListenableBuilder(
  listenable: controller,
  builder: (context, _) => Icon(
    controller.isOpen ? Icons.expand_less : Icons.expand_more,
  ),
),
```

The controller is owned by the builder: do not dispose it yourself.

### Full-screen overlays

By default the overlay is inserted into the root `Overlay`. Set
`useRootOverlay: false` to insert it into the nearest ancestor `Overlay`
instead.

## Example

The [`example`](example) app contains a playground with a scrollable menu, a
resizing city search, a blurred profile popover, horizontal reactions,
responsive alignment, a centered direction playground with an "open all"
button, a draggable anchor button to test flipping and clamping, and overlap
mode:

```sh
cd example
flutter run -d chrome
```

## Good to know

- The overlay is inserted into the `Overlay`, not into the `Navigator`, so it
  does not participate in route transitions and the system back button does not
  close it by default. Wrap your screen in `PopScope` and call
  `controller.close()` if you need that behavior.
- The widget is position-based, not a route: it is best suited for menus,
  popovers and tooltip-style content rather than full dialogs.
- If you animate the overlay content yourself, keep the animated wrapper
  outside the measured child; the builder measures the unanimated content.
- The overlay is hosted by an `OverlayPortal` owned by the anchor. If the
  anchor is unmounted while the overlay is open (for example a list item is
  recycled), the overlay closes with it.

## License

MIT — see [LICENSE](LICENSE).
