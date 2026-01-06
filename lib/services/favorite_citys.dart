import 'package:shared_preferences/shared_preferences.dart';

class FavoriteCitys {
  static const String key = "favorite_citys";

  //Lấy danh sách thành phố yêu thích
  static Future<List<String>> getFavoriteCitys() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(key) ?? [];
  }

  //Thêm thành phố yêu thích
  static Future<void> addFavoriteCity(String city) async {
    final prefs = await SharedPreferences.getInstance();
    final favoriteCitys = prefs.getStringList(key) ?? [];

    if (!favoriteCitys.contains(city)) {
      favoriteCitys.add(city);
      await prefs.setStringList(key, favoriteCitys);
    }
  }

  // Xóa thành phố
  static Future<void> removeFavorite(String city) async {
    final prefs = await SharedPreferences.getInstance();
    final favorites = prefs.getStringList(key) ?? [];

    favorites.remove(city);
    await prefs.setStringList(key, favorites);
  }

  // Kiểm tra đã yêu thích chưa
  static Future<bool> isFavorite(String city) async {
    final favorites = await getFavoriteCitys();
    return favorites.contains(city);
  }
}
