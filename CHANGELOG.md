## 0.3.1

- Fix: overlays configured with `OverlayOverflowBehavior.follow` (the default)
  now clamp their initial placement to the screen on the cross axis. The
  opening axis stays attached to the anchor and overflows when the content does
  not fit on that side, so the overlay never covers its anchor, and it only
  leaves the screen while following the anchor.
- `maintainAlignment: false` re-adapts the follow offsets when the overlay
  flips sides, and is now documented and tested for dynamic flipping while
  scrolling (the overlay flips back and forth as the anchor moves).

## 0.3.0

- The overlay is now hosted by an `OverlayPortal` instead of a raw
  `OverlayEntry`, and its placement is resolved during layout from the anchor's
  current paint transform. The overlay follows its anchor within the same frame
  while scrolling or while the anchor is moved by a transform or animation: no
  more post-frame hops and no dependency on `Scrollable.maybeOf`.
- Removed the scroll listener and the metrics observer: following the anchor
  works with any scrollable (including nested ones) and with any ancestor
  movement.
- Nested overlays work: `Tooltip`, `MenuAnchor`, `DropdownMenu` and another
  `AdaptiveOverlayBuilder` can live inside the overlay content without
  `RenderFollowerLayer` assertions.
- The overlay content now inherits the anchor's context (themes, `MediaQuery`
  and inherited widgets) directly, like any `OverlayPortal`.
- If the anchor is unmounted (for example a list item is recycled), the overlay
  is closed with it instead of staying at a stale position.
- Closing the overlay in the same frame it was opened no longer leaves an empty
  overlay mounted.
- Add `overflowBehavior` (`OverlayOverflowBehavior` / `OverlayAxisBehavior`) to
  choose, per screen axis, whether the overlay follows the anchor outside the
  screen or stops at the screen edge. The default follows the anchor on both
  axes; pass `OverlayOverflowBehavior.clamp` to keep the overlay on screen.
- `OverlayPosition` implements `==` / `hashCode`.

## 0.2.0

- `blockOuterInteractions` now defaults to `false`: the page behind the overlay
  stays scrollable and interactive, and the overlay follows the anchor while it
  scrolls. Set it to `true` to make the overlay modal.
- The overlay no longer constrains its content along the opening axis. Fixed
  content keeps its natural size and can overflow off-screen instead of being
  squashed into an overflow; scrollable content should clamp itself with
  `OverlayPosition.availableHeight` / `availableWidth`.
- Overlays re-measure on window metric changes (resize, pixel ratio, insets),
  so the surface stays attached to the anchor and clamping uses fresh bounds.
- The package no longer depends on Material. `OverlaySurface` is built from
  widgets primitives. Wrap Material content in a transparent `Material`
  ancestor; the example app does it for its overlay content.
- Add `OverlaySurface.shadowColor` and `AdaptiveOverlayBuilder.shadowColor`.

## 0.1.1

- Fix README image URLs so the header banner and screenshots render on pub.dev.

## 0.1.0

- Initial release.
- Anchored overlays with automatic measurement, flipping and screen-clamping.
- Twelve alignments plus `adjacent` and `overlap` anchor modes.
- Animated reveal, optional backdrop filter and outside-tap dismissal.
- Progressive reveal along the opening axis. The surface is drawn outside the
  reveal clip, so its shadow and elevation are never cut off.
- Directional surface shadow: the shadow is offset towards the reveal
  direction (down for dropdowns opening below the anchor, up for those opening
  above, and sideways for horizontal openings).
- `OverlaySurface` and `surfaceBuilder` to customize the surface (or remove
  it). `surfaceBuilder` receives an `OverlayRevealInfo` with the resolved
  alignment, attached edge and growth direction.
- OverlayPortal-based widgets (`Tooltip`, `MenuAnchor`, `DropdownMenu`) work
  inside the overlay content.
- `OverlayController` for programmatic open/close/toggle.
- `OverlayPosition` exposes the resolved geometry and available space.
- Changing the preferred `alignment` while the overlay is open now
  re-evaluates the side even when `maintainAlignment` is true.
