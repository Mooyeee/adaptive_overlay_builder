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
