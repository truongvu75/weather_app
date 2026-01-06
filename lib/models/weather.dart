class Weather {
  final String cityName;
  final double temperature; // max temp hoặc trung bình
  final double feels_like;
  final String description;
  final String main; // trạng thái: Sunny, Rain...
  final int humidity;
  final double windSpeed;
  final double lat;
  final double lon;
  final int conditionCode;

  Weather({
    required this.cityName,
    required this.temperature,
    required this.feels_like,
    required this.description,
    required this.main,
    required this.humidity,
    required this.windSpeed,
    required this.lat,
    required this.lon,
    required this.conditionCode,
  });

  factory Weather.fromJson(Map<String, dynamic> json) {
    final forecastDay = json['forecast']['forecastday'][0]; // lấy ngày đầu tiên
    final day = forecastDay['day'];

    return Weather(
      cityName: json['location']['name'] ?? '',
      temperature: (day['avgtemp_c'] ?? 0).toDouble(),
      feels_like: (day['avgtemp_c'] ?? 0)
          .toDouble(), // WeatherAPI không có feels_like
      description: day['condition']['text'] ?? '',
      main: day['condition']['text'] ?? '',
      humidity: day['avghumidity'] ?? 0,
      windSpeed: (day['maxwind_kph'] ?? 0).toDouble(),
      lat: (json['location']['lat'] ?? 0).toDouble(),
      lon: (json['location']['lon'] ?? 0).toDouble(),
      conditionCode:
          json['forecast']['forecastday'][0]['day']['condition']['code'],
    );
  }
}
