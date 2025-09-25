import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../models/hazard_model.dart';

class MapScreenFlutter extends StatelessWidget {
  final List<Hazard> hazards;

  MapScreenFlutter({required this.hazards});

  @override
  Widget build(BuildContext context) {
    // Default center if no hazards
    LatLng center = hazards.isNotEmpty
        ? LatLng(hazards[0].latitude, hazards[0].longitude)
        : LatLng(0, 0);

    return Scaffold(
      appBar: AppBar(title: Text('Hazard Map')),
      body: FlutterMap(
        options: MapOptions(initialCenter: center, initialZoom: 13.0),
        children: [
          TileLayer(
            urlTemplate: "https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png",
            subdomains: ['a', 'b', 'c'],
            userAgentPackageName: 'com.example.ocean_guard_new',
          ),
          MarkerLayer(
            markers: hazards
                .map(
                  (hazard) => Marker(
                    width: 80.0,
                    height: 80.0,
                    point: LatLng(hazard.latitude, hazard.longitude),
                    child: Tooltip(
                      message:
                          "${hazard.title}\nReported by ${hazard.userName}",
                      child: Icon(
                        Icons.location_pin,
                        color: Colors.redAccent,
                        size: 40,
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }
}
