import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

void main() => runApp(const App());

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(home: MapPage());
  }
}

/// Mimics a common real-world pattern where the widget hosting the map
/// does not have its final size on the very first layout pass - e.g. an
/// `Expanded`/`Flexible` inside a not-yet-measured parent, an
/// `AnimatedSize`, or a lazily-revealed tab.
///
/// This reports [Size.zero] to its child for exactly one frame, then
/// resizes to fill the available space.
class DelayedReveal extends StatefulWidget {
  const DelayedReveal({super.key, required this.child});

  final Widget child;

  @override
  State<DelayedReveal> createState() => _DelayedRevealState();
}

class _DelayedRevealState extends State<DelayedReveal> {
  bool _revealed = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _revealed = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: _revealed ? double.infinity : 0,
      height: _revealed ? double.infinity : 0,
      child: widget.child,
    );
  }
}

class MapPage extends StatelessWidget {
  const MapPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: DelayedReveal(
        child: FlutterMap(
          options: MapOptions(
            // If the bug reproduces, the map ends up zoomed all the way out
            // to the whole world instead of framing this bounds (roughly
            // Germany/Switzerland/Austria).
            initialCameraFit: CameraFit.bounds(
              bounds: LatLngBounds(
                LatLng(47.5, 7.5),
                LatLng(52.5, 14.5),
              ),
              padding: const EdgeInsets.all(50),
            ),
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.example.flutter_map_mre',
            ),
          ],
        ),
      ),
    );
  }
}
