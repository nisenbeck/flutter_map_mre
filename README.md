# flutter_map MRE - Zero-size initial camera fit race

Minimal reproducible example for a flutter_map bug where `initialCameraFit`
can silently apply against a zero-sized parent, permanently locking in the
wrong (fully zoomed-out) camera position.

Repo: https://github.com/nisenbeck/flutter_map_mre

## Reproducing the bug

```bash
git clone https://github.com/nisenbeck/flutter_map_mre
cd flutter_map_mre
git checkout repro/zero-size-initial-fit
flutter pub get
flutter run
```

`lib/main.dart` wraps the map in `DelayedReveal`, a widget that reports
`Size.zero` for exactly one frame before resizing to fill the screen -
mimicking a common real-world pattern (e.g. an `Expanded`/`Flexible` inside
a not-yet-measured parent, an `AnimatedSize`, a lazily-revealed tab).

**Expected:** the map opens framed on the configured bounds (roughly
Germany/Switzerland/Austria).

**Actual (when the bug reproduces):** the map opens zoomed all the way out
to the whole world, and stays that way until you manually pan or zoom.

This is timing-sensitive - if it doesn't reproduce on the very first launch,
use hot restart (`R` in the `flutter run` terminal) a few times.

## Environment

- flutter_map: 8.3.1
- Flutter: 3.44.2

## Root cause

`_FlutterMapStateContainer._parentConstraintsAreSet` (in
`lib/src/map/widget.dart`) is meant to distinguish "constraints are zero
because the platform hasn't resolved yet" from "constraints are zero
because the parent widget actually gave zero space", but its `||`-based
check returns `true` (i.e. "proceed") as soon as `MediaQuery` reports a
non-zero screen size - which is true almost immediately on real devices,
even while the map's own `LayoutBuilder` constraints are still zero for one
frame. `initialCameraFit` then gets applied against a zero-sized camera,
producing a degenerate (fully zoomed-out) result, and is never retried once
the real size arrives.

See the corresponding flutter_map issue and pull request for the full
analysis and fix.
