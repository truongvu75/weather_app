import 'package:flutter/material.dart';
import 'package:weather_app/screens/favorite_screen.dart';
import 'package:weather_app/services/favorite_citys.dart';
import '../models/weather.dart';
import '../services/weather_service.dart';
import '../models/dailyforecast.dart';
import '../models/forecast3H.dart';
import 'dart:ui';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _controller = TextEditingController();
  final WeatherService _service = WeatherService();

  bool isFavorite = false;

  @override
  void initState() {
    super.initState();
  }

  Weather? _weather;
  List<Forecast3H> _forecast3H = []; //DS các dự báo 3 giờ
  List<DailyForecast> _dailyForecast = []; //DS các dự báo 7 ngày

  bool _loading = false;
  String? _error;

  void checkFavorite() async {
    // Kiểm tra xem thành phố hiện tại có trong danh sách yêu thích không
    // Cập nhật trạng thái isFavorite tương ứng
    final result = await FavoriteCitys.isFavorite(_weather?.cityName ?? '');

    if (!mounted) return;

    setState(() {
      isFavorite = result;
    });
  }

  // ICON THEO THỜI TIẾT
  IconData getWeatherIcon(int code) {
    if (code == 1000) {
      return Icons.wb_sunny; // Sunny
    } else if (code >= 1003 && code <= 1009) {
      return Icons.cloud; // Cloudy
    } else if (code >= 1063 && code <= 1201) {
      return Icons.cloudy_snowing; // Rain
    } else if (code >= 1273 && code <= 1276) {
      return Icons.flash_on; // Thunderstorm
    } else if (code >= 1210 && code <= 1237) {
      return Icons.ac_unit; // Snow
    } else {
      return Icons.cloud; // Mặc định là Cloudy
    }
  }

  /// ================= BACKGROUND =================
  String getBackground(int code) {
    if (code == 1000) {
      return "assets/images/clear.jpg"; // Sunny
    } else if (code >= 1003 && code <= 1009) {
      return "assets/images/clouds.jpg"; // Cloudy
    } else if (code >= 1063 && code <= 1201) {
      return "assets/images/rain.jpg"; // Rain
    } else if (code >= 1273 && code <= 1276) {
      return "assets/images/clouds.jpg"; // Thunderstorm
    } else if (code >= 1210 && code <= 1237) {
      return "assets/images/snow.jpg"; // Snow
    } else {
      return "assets/images/clouds.jpg";
    }
  }

  /// ================ LẤY DỮ LIỆU THỜI TIẾT ================
  Future<void> fetchWeather() async {
    if (_controller.text.trim().isEmpty) return;

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final weather = await _service.getWeather(_controller.text.trim());
      final forecast3H = await _service.getForecast3H(_controller.text.trim());
      final dailyForecast = await _service.getDailyForecast(
        _controller.text.trim(),
      );

      setState(() {
        _weather = weather;
        _forecast3H = forecast3H;
        _dailyForecast = dailyForecast;
      });

      checkFavorite();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Không tìm thấy thành phố 😢"),
          behavior: SnackBarBehavior.floating,
          duration: Duration(seconds: 3),
        ),
      );
    }

    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: Drawer(
        child: ListView(
          children: [
            const DrawerHeader(
              decoration: BoxDecoration(color: Color.fromARGB(255, 37, 36, 36)),
              child: Text(
                "Weather App",
                style: TextStyle(color: Colors.white, fontSize: 20),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.favorite),
              title: const Text("Thành phố yêu thích"),
              onTap: () async {
                Navigator.pop(context);

                final selectedCity = await Navigator.push<String>(
                  context,
                  MaterialPageRoute(builder: (_) => const FavoriteScreen()),
                );

                if (selectedCity != null) {
                  _controller.text = selectedCity;
                  fetchWeather();
                }
              },
            ),
          ],
        ),
      ),

      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: MediaQuery.of(context).size.height,
                ),
                child: Column(
                  children: [
                    Container(
                      constraints: BoxConstraints(
                        minHeight: MediaQuery.of(context).size.height,
                      ),
                      width: double.infinity,
                      decoration: BoxDecoration(
                        image: DecorationImage(
                          image: AssetImage(
                            _weather == null
                                ? "assets/images/clouds.jpg"
                                : getBackground(_weather!.conditionCode),
                          ),
                          fit: BoxFit.cover,
                          alignment: Alignment.topCenter, //tránh kéo giãn
                        ),
                      ),
                      child: Container(
                        padding: const EdgeInsets.only(
                          left: 20,
                          right: 20,
                          top: 10,
                        ),
                        child: Column(
                          children: [
                            SafeArea(
                              child: Padding(
                                padding: const EdgeInsets.only(bottom: 8.0),
                                child: Row(
                                  children: [
                                    Builder(
                                      builder: (context) => IconButton(
                                        icon: const Icon(
                                          Icons.menu,
                                          color: Colors.white,
                                        ),
                                        onPressed: () {
                                          Scaffold.of(context).openDrawer();
                                        },
                                      ),
                                    ),
                                    const Spacer(),
                                    IconButton(
                                      onPressed: () async {
                                        if (_weather == null) return;

                                        if (isFavorite) {
                                          await FavoriteCitys.removeFavorite(
                                            _weather!.cityName,
                                          );
                                        } else {
                                          await FavoriteCitys.addFavoriteCity(
                                            _weather!.cityName,
                                          );
                                        }

                                        setState(() {
                                          isFavorite = !isFavorite;
                                        });
                                      },
                                      icon: Icon(
                                        isFavorite
                                            ? Icons.favorite
                                            : Icons.favorite_border,
                                        color: Colors.white,
                                      ),
                                    ),
                                    IconButton(
                                      icon: const Icon(
                                        Icons.settings,
                                        color: Colors.white,
                                      ),
                                      onPressed: () {},
                                    ),
                                  ],
                                ),
                              ),
                            ),

                            /// ====== INPUT TÊN THÀNH PHỐ ======
                            ClipRRect(
                              borderRadius: BorderRadius.circular(20),
                              child: BackdropFilter(
                                filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                                child: TextField(
                                  controller: _controller,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                  ),
                                  decoration: InputDecoration(
                                    hintText: "Nhập tên thành phố",
                                    hintStyle: TextStyle(
                                      color: Colors.white.withOpacity(0.7),
                                    ),
                                    filled: true,
                                    fillColor: Colors.white.withOpacity(0.2),
                                    prefixIcon: const Icon(
                                      Icons.location_on,
                                      color: Colors.white,
                                    ),
                                    suffixIcon: IconButton(
                                      icon: const Icon(
                                        Icons.search,
                                        color: Colors.white,
                                      ),
                                      onPressed: fetchWeather,
                                    ),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(20),
                                      borderSide: BorderSide.none,
                                    ),
                                    contentPadding: const EdgeInsets.symmetric(
                                      vertical: 14,
                                      horizontal: 16,
                                    ),
                                  ),
                                  onSubmitted: (_) => fetchWeather(),
                                ),
                              ),
                            ),

                            const SizedBox(height: 20),

                            if (_weather == null) ...[
                              _emptySearch(),
                            ] else if (_weather != null) ...[
                              Text(
                                _weather!.cityName,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                //Nhiệt độ
                                _weather!.temperature.round().toString() + "°",
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 60,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                _weather!.description,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 20,
                                ),
                              ),
                              Text(
                                "Cảm giác như: ${_weather!.feels_like}°",
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                ),
                              ),
                              Row(
                                children: [
                                  Expanded(
                                    child: _infoItem(
                                      Icons.opacity,
                                      "Độ ẩm",
                                      "${_weather!.humidity}%",
                                    ),
                                  ),
                                  Expanded(
                                    child: _infoItem(
                                      Icons.air,
                                      "Gió",
                                      "${_weather!.windSpeed} m/s",
                                    ),
                                  ),
                                ],
                              ),
                            ],
                            const SizedBox(height: 20),
                            SizedBox(
                              height: 110,
                              child: ListView.builder(
                                scrollDirection: Axis.horizontal,
                                itemCount: _forecast3H.length,
                                itemBuilder: (context, index) {
                                  final item = _forecast3H[index];
                                  return Container(
                                    width: 80,
                                    margin: const EdgeInsets.only(
                                      top: 8,
                                      bottom: 8,
                                    ),
                                    padding: const EdgeInsets.only(
                                      top: 5,
                                      bottom: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color.fromARGB(
                                        255,
                                        100,
                                        129,
                                        153,
                                      ).withOpacity(0.3),
                                    ),
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          "${item.time.hour}:00",
                                          style: const TextStyle(
                                            color: Colors.white,
                                          ),
                                        ),
                                        Icon(
                                          getWeatherIcon(item.conditionCode),
                                          color: Colors.white,
                                        ),
                                        Text(
                                          "${item.temperature.round()}°C",
                                          style: const TextStyle(
                                            color: Colors.white,
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                            ),
                            const SizedBox(height: 20),

                            /// DỰ BÁO 7 NGÀY
                            duBao7Ngay(),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ), //Chiều cao màn hình,
            ),
    );
  }

  Widget duBao7Ngay() {
    if (_dailyForecast.isEmpty) return const SizedBox();

    return Column(
      children: [
        const Text(
          "DỰ BÁO 7 NGÀY",
          style: TextStyle(
            color: Colors.white70,
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 10),

        ..._dailyForecast.map((day) => _forecastItem(day)).toList(),
      ],
    );
  }

  /// ITEM ICON THÔNG TIN
  Widget _infoItem(IconData icon, String label, String value) {
    return Column(
      children: [
        Icon(icon, color: Colors.white),
        const SizedBox(height: 5),
        Text(value, style: const TextStyle(color: Colors.white)),
        Text(
          label,
          style: const TextStyle(color: Colors.white70, fontSize: 12),
        ),
      ],
    );
  }

  String _getDayName(DateTime date) {
    final now = DateTime.now();
    final difference = date
        .difference(DateTime(now.year, now.month, now.day))
        .inDays;

    switch (difference) {
      case 0:
        return "Hôm nay";
      case 1:
        return "Ngày mai";
      case 2:
        return "Ngày kia";
      default:
        return [
          'Thứ 2',
          'Thứ 3',
          'Thứ 4',
          'Thứ 5',
          'Thứ 6',
          'Thứ 7',
          'Chủ nhật',
        ][date.weekday - 1];
    }
  }

  Widget _forecastItem(DailyForecast day) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          /// Thứ
          SizedBox(
            width: 60,
            child: Text(
              _getDayName(day.date),
              style: const TextStyle(color: Colors.white),
            ),
          ),

          /// Icon
          Icon(getWeatherIcon(day.conditionCode), color: Colors.white),

          const SizedBox(width: 8),

          /// Min temp
          SizedBox(
            width: 40,
            child: Text(
              "${day.minTemp.round()}°",
              style: const TextStyle(color: Colors.white70),
            ),
          ),

          /// Thanh nhiệt độ
          Expanded(
            child: Container(
              height: 4,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(4),
                gradient: const LinearGradient(
                  colors: [Colors.blue, Colors.orange],
                ),
              ),
            ),
          ),

          /// Max temp
          SizedBox(
            width: 40,
            child: Text(
              "${day.maxTemp.round()}°",
              style: const TextStyle(color: Colors.white),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }

  Widget _emptySearch() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const SizedBox(height: 120),
        const Icon(Icons.location_city, size: 80, color: Colors.white70),
        const SizedBox(height: 16),
        const Text(
          "Chưa có thành phố nào",
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          "Nhập tên thành phố để xem dự báo thời tiết",
          style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 14),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 20),
        ElevatedButton.icon(
          onPressed: () {
            FocusScope.of(context).requestFocus(FocusNode());
          },
          icon: const Icon(Icons.search),
          label: const Text("Bắt đầu tìm kiếm"),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.white.withOpacity(0.25),
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
          ),
        ),
      ],
    );
  }
}
