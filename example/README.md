# adaptive_overlay_builder example

A small playground that shows the package in action:

```sh
flutter pub get
flutter run -d chrome
```

The demo includes:

- a scrollable workspace menu constrained by
  `OverlayPosition.availableHeight`;
- a live-filtering city picker that **resizes its overlay** to fit the
  results;
- a profile card with an animated blurred backdrop;
- horizontal reactions with a stadium-shaped surface;
- a responsive alignment that switches between below and beside;
- a centered direction playground with an **Open all four** button for a
  single screenshot;
- `OverlayAnchorMode.overlap`;
- a draggable anchor button with preferred alignment chips and position
  presets, to test flipping and clamping anywhere on the screen;
- a light/dark theme toggle.
