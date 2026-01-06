class Forecast3H {
  final DateTime time;
  final double temperature;
  final int conditionCode;

  Forecast3H({
    required this.time,
    required this.temperature,
    required this.conditionCode,
  });

  factory Forecast3H.fromJson(Map<String, dynamic> json) {
    return Forecast3H(
      time: DateTime.parse(json['time']),
      temperature: (json['temp_c'] as num).toDouble(),
      conditionCode: json['condition']['code'] as int,
    );
  }
}
