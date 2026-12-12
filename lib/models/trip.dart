/// Un voyage planifié : destination, dates, notes.
class Trip {
  final String id;
  final String countryName;
  final String destination;
  final DateTime startDate;
  final DateTime endDate;
  final String notes;

  const Trip({
    required this.id,
    required this.countryName,
    required this.destination,
    required this.startDate,
    required this.endDate,
    required this.notes,
  });

  static String formatDate(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/'
      '${d.month.toString().padLeft(2, '0')}/${d.year}';

  String get dateRange => '${formatDate(startDate)} → ${formatDate(endDate)}';

  factory Trip.fromJson(Map<String, dynamic> json) => Trip(
        id: json['id'] as String,
        countryName: json['countryName'] as String,
        destination: json['destination'] as String,
        startDate: DateTime.parse(json['startDate'] as String),
        endDate: DateTime.parse(json['endDate'] as String),
        notes: (json['notes'] as String?) ?? '',
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'countryName': countryName,
        'destination': destination,
        'startDate': startDate.toIso8601String(),
        'endDate': endDate.toIso8601String(),
        'notes': notes,
      };
}
