import 'package:latlong2/latlong.dart';

/// Approximate demo stop positions in Multan; not surveyed pickup bays.
abstract final class MultanLocations {
  static const stops = <String, LatLng>{
    'BZU Main Gate': LatLng(30.2638, 71.5105),
    'Bosan Road': LatLng(30.2440, 71.5020),
    'Gulgasht Colony': LatLng(30.2303, 71.4741),
    'Gol Bagh': LatLng(30.2237, 71.4755),
    'Chungi No. 9': LatLng(30.2187, 71.4750),
    'Nishtar Hospital': LatLng(30.2023, 71.4506),
    'Multan Cantt Railway Station': LatLng(30.1801, 71.4447),
    'Multan International Airport': LatLng(30.2033, 71.4192),
    'Multan Transport Depot': LatLng(30.1780, 71.4480),
    'Daulat Gate': LatLng(30.1981, 71.4770),
    'Hussain Agahi Bazaar': LatLng(30.1992, 71.4688),
  };
  static const blueStops = [
    'BZU Main Gate',
    'Bosan Road',
    'Gulgasht Colony',
    'Gol Bagh',
    'Chungi No. 9',
    'Nishtar Hospital',
    'Multan Cantt Railway Station',
  ];
}
