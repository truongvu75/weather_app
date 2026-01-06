import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:weather_app/models/forecast3H.dart';
import '../models/weather.dart';
import '../models/dailyforecast.dart';

class WeatherService {
  static const String apiKey = "859be678e8b743d99eb90456260401";
  static const String baseUrl = "https://api.weatherapi.com/v1/forecast.json";

  /// Lấy tất cả dữ liệu (Hiện tại, Theo giờ, Theo ngày) trong 1 lần gọi
  Future<Map<String, dynamic>> getAllWeatherData(String city) async {
    // Lấy dự báo 7 ngày, bao gồm cả dữ liệu theo giờ
    final url = Uri.parse(
      "$baseUrl?key=$apiKey&q=$city&days=7&aqi=no&alerts=no&lang=vi",
    );

    final response = await http.get(url);

    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception("Không lấy được dữ liệu thời tiết từ WeatherAPI");
    }
  }

  /// 1. Lấy thời tiết hiện tại
  Future<Weather> getWeather(String city) async {
    final data = await getAllWeatherData(city);
    return Weather.fromJson(data);
  }

  Future<List<Forecast3H>> getForecast3H(String city) async {
    final data = await getAllWeatherData(city);

    // WeatherAPI trả về 24 giờ trong ngày đầu tiên [0]
    final List hourlyList = data['forecast']['forecastday'][0]['hour'];
    return hourlyList.map((e) => Forecast3H.fromJson(e)).toList();
  }

  /// 3. Lấy dự báo hàng ngày (7 ngày)
  Future<List<DailyForecast>> getDailyForecast(String city) async {
    final data = await getAllWeatherData(city);

    final List dailyList = data['forecast']['forecastday'];

    return dailyList.map((e) => DailyForecast.fromJson(e)).toList();
  }
}
