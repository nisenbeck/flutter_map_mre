# flutter_map MRE - Fling gesture NaN crash

Minimal reproducible example for a flutter_map crash triggered by a fling
(pan-release) gesture, which corrupts the map camera's position with
`NaN`/`Infinity`.

Repo: https://github.com/nisenbeck/flutter_map_mre

## Reproducing the crash

```bash
git clone https://github.com/nisenbeck/flutter_map_mre
cd flutter_map_mre
git checkout repro/fling-nan-crash
flutter pub get
flutter run
```

This needs a **physical touchscreen device** - the exact micro-timing of
pointer samples that triggers this is very hard to force through a desktop
mouse or synthetic gestures.

Perform a fast pan/flick gesture on the map where your finger ends close to
where it started (e.g. a quick flick that curves back near the start
point). The app crashes with:

```
Unhandled error: Unsupported operation: Infinity or NaN toInt
#0      double.toInt (dart:core-patch/double.dart)
#1      double.floor (dart:core-patch/double.dart:201:34)
#2      _floor (package:flutter_map/src/layer/tile_layer/tile_range.dart:36:25)
#3      new DiscreteTileRange.fromPixelBounds (package:flutter_map/src/layer/tile_layer/tile_range.dart:61:9)
#4      TileRangeCalculator.calculate (package:flutter_map/src/layer/tile_layer/tile_range_calculator.dart:31:30)
#5      _TileLayerState._onTileUpdateEvent (package:flutter_map/src/layer/tile_layer/tile_layer.dart:632:51)
```

## Environment

- flutter_map: 8.3.1 (also reproduces on 8.3.0; does **not** reproduce on 8.2.2)
- Flutter: 3.44.2

## Root cause

A fling gesture can end with both the final tracked pointer segment and the
overall drag offset having zero length, even though the gesture recognizer
still reports a velocity above the fling threshold. flutter_map then
divides by that zero-length offset to determine the fling direction,
producing `0.0 / 0.0 = NaN`, which corrupts the camera position on every
subsequent animation tick.

See the corresponding flutter_map issue and pull request for the full
analysis and fix.
