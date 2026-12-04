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

  factory PinnedLocation.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final name = json['name'];
    final timezone = json['timezone'];
    if (id is! String ||
        id.isEmpty ||
        name is! String ||
        name.isEmpty ||
        timezone is! String ||
        timezone.isEmpty) {
      throw const FormatException('Malformed pinned location');
    }
    return PinnedLocation(
      id: id,
      name: name,
      timezone: timezone,
      lat: (json['lat'] as num?)?.toDouble() ?? 0.0,
      lon: (json['lon'] as num?)?.toDouble() ?? 0.0,
    );
  }
}
