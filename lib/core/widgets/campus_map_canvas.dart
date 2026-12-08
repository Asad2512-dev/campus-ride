import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:campusride/core/constants/app_colors.dart';
import 'package:campusride/data/demo/multan_locations.dart';

/// OpenStreetMap basemap with approximate Multan demo stops and bus position.
class CampusMapCanvas extends StatelessWidget {
  const CampusMapCanvas({
    super.key,
    this.progress = 0.42,
    this.stopNames = MultanLocations.blueStops,
    this.busLabel = 'Bus #04',
    this.fleetPositions,
    this.showRoute = true,
  });

  final double progress;
  final List<String> stopNames;
  final String busLabel;
  final bool showRoute;
  final Map<String, LatLng>? fleetPositions;

  Future<void> _openAttribution(BuildContext context) async {
    const address = 'https://www.openstreetmap.org/copyright';
    try {
      if (await launchUrl(
        Uri.parse(address),
        mode: LaunchMode.externalApplication,
      )) {
        return;
      }
    } on PlatformException {
      // A native plugin can be unavailable after a hot restart.
    } on MissingPluginException {
      // Keep the copyright information accessible without a browser plugin.
    }
    if (!context.mounted) return;
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('OpenStreetMap attribution'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Map data © OpenStreetMap contributors, licensed under the Open Database License (ODbL).',
            ),
            SizedBox(height: 12),
            Text('The browser could not open. You can copy this address:'),
            SizedBox(height: 8),
            SelectableText(address),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final located = stopNames.where(MultanLocations.stops.containsKey).toList();
    final points = located.map((name) => MultanLocations.stops[name]!).toList();
    final route = points.isEmpty ? [const LatLng(30.1984, 71.4687)] : points;
    final position = progress.clamp(0.0, 1.0) * (route.length - 1);
    final start = route[position.floor()];
    final end = route[position.ceil()];
    final fraction = position - position.floor();
    final bus = LatLng(
      start.latitude + (end.latitude - start.latitude) * fraction,
      start.longitude + (end.longitude - start.longitude) * fraction,
    );
    return FlutterMap(
      key: ValueKey(stopNames.join('|')),
      options: MapOptions(
        initialCenter: route.first,
        initialZoom: 12,
        initialCameraFit: points.length > 1
            ? CameraFit.bounds(
                bounds: LatLngBounds.fromPoints(points),
                padding: const EdgeInsets.fromLTRB(36, 42, 36, 42),
              )
            : null,
        interactionOptions: const InteractionOptions(
          flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
        ),
      ),
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'com.example.campusride',
          maxNativeZoom: 19,
        ),
        if (showRoute && points.length > 1)
          PolylineLayer(
            polylines: [
              Polyline(
                points: points,
                color: AppColors.primaryGreen,
                strokeWidth: 4,
              ),
            ],
          ),
        MarkerLayer(
          markers: [
            for (var i = 0; i < points.length; i++)
              Marker(
                point: points[i],
                width: 28,
                height: 28,
                child: Tooltip(
                  message: located[i],
                  child: const Icon(
                    Icons.location_on,
                    color: AppColors.primaryGreen,
                  ),
                ),
              ),
            for (final vehicle
                in (fleetPositions ??
                        (points.isEmpty ? <String, LatLng>{} : {busLabel: bus}))
                    .entries)
              Marker(
                point: vehicle.value,
                width: 36,
                height: 36,
                child: Tooltip(
                  message: '${vehicle.key} • Demo location',
                  child: const DecoratedBox(
                    decoration: BoxDecoration(
                      color: AppColors.forestGreen,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.directions_bus_rounded,
                      color: Colors.white,
                      size: 22,
                    ),
                  ),
                ),
              ),
          ],
        ),
        Align(
          alignment: Alignment.bottomLeft,
          child: Padding(
            padding: const EdgeInsets.only(bottom: 24),
            child: Container(
              color: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              child: const Text(
                'Demo stops • illustrative route',
                style: TextStyle(fontSize: 9),
              ),
            ),
          ),
        ),
        Align(
          alignment: Alignment.bottomRight,
          child: Material(
            color: Colors.white,
            child: InkWell(
              onTap: () => _openAttribution(context),
              child: const Padding(
                padding: EdgeInsets.all(4),
                child: Text(
                  '© OpenStreetMap contributors',
                  style: TextStyle(fontSize: 10, color: Colors.black87),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
