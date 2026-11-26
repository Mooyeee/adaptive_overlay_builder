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
