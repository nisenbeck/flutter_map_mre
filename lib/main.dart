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

class MapPage extends StatefulWidget {
  const MapPage({super.key});

  @override
  State<MapPage> createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> {
  @override
  Widget build(BuildContext context) {
    // A new CameraFit instance on every rebuild is the trigger:
    // flutter_map 8.3.0 re-applies initialCameraFit when the object reference
    // changes, and doing so during an active pan gesture produces NaN camera
    // coordinates, causing an unhandled exception in TileRangeCalculator.
    final cameraFit = CameraFit.bounds(
      bounds: LatLngBounds(
        LatLng(47.5, 7.5),
        LatLng(52.5, 14.5),
      ),
      padding: const EdgeInsets.all(50),
    );

    return Scaffold(
      body: FlutterMap(
        options: MapOptions(
          initialCameraFit: cameraFit,
          onPositionChanged: (_, hasGesture) {
            if (hasGesture) setState(() {});
          },
        ),
        children: [
          TileLayer(
            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
            userAgentPackageName: 'com.example.flutter_map_mre',
          ),
        ],
      ),
    );
  }
}
