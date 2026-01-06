class DailyForecast {
  final DateTime date;
  final double minTemp;
  final double maxTemp;
  final int conditionCode;
  final String description;

  DailyForecast({
    required this.date,
    required this.minTemp,
    required this.maxTemp,
    required this.conditionCode,
    required this.description,
  });

  factory DailyForecast.fromJson(Map<String, dynamic> json) {
    final day = json['day'];
    final condition = day['condition'];

    return DailyForecast(
      date: DateTime.parse(json['date']),
      minTemp: (day['mintemp_c'] ?? 0).toDouble(),
      maxTemp: (day['maxtemp_c'] ?? 0).toDouble(),
      conditionCode: condition['code'],
      description: condition['text'],
    );
  }
}
