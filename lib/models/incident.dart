class Incident {
  final int? id;
  final DateTime triggeredAt;
  final String latitude;
  final String longitude;
  final String locationAddress;
  final bool wasCancelled;

  Incident({
    this.id,
    required this.triggeredAt,
    required this.latitude,
    required this.longitude,
    required this.locationAddress,
    this.wasCancelled = false,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'triggered_at': triggeredAt.toIso8601String(),
        'latitude': latitude,
        'longitude': longitude,
        'location_address': locationAddress,
        'was_cancelled': wasCancelled ? 1 : 0,
      };

  factory Incident.fromMap(Map<String, dynamic> map) => Incident(
        id: map['id'],
        triggeredAt: DateTime.parse(map['triggered_at']),
        latitude: map['latitude'],
        longitude: map['longitude'],
        locationAddress: map['location_address'],
        wasCancelled: map['was_cancelled'] == 1,
      );
}
