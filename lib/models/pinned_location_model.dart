// lib/models/pinned_location_model.dart
class PinnedLocation {
  final String id;
  final String name;
  final String timezone; // e.g. 'Asia/Kuala_Lumpur'
  final double lat;
  final double lon;

  PinnedLocation({
    required this.id,
    required this.name,
    required this.timezone,
    required this.lat,
    required this.lon,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'timezone': timezone,
        'lat': lat,
        'lon': lon,
      };

  factory PinnedLocation.fromJson(Map<String, dynamic> json) => PinnedLocation(
        id: json['id'],
        name: json['name'],
        timezone: json['timezone'],
        lat: json['lat'],
        lon: json['lon'],
      );
}
