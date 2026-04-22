# flutter_map MRE - Issue #2199

Minimal reproducible example for [flutter_map issue #2199](https://github.com/fleaflet/flutter_map/issues/2199).

## Reproducing the crash

```
flutter run
```

Pan the map. The app crashes with:

```
Exception: LatLng is not finite: LatLng(latitude:NaN, longitude:NaN)
```

## Environment

- flutter_map: 8.3.0
- Flutter: 3.41.7
