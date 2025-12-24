// SharedPreferences package - key-value локал хадгалалт
import 'package:shared_preferences/shared_preferences.dart';

class PreferencesService {
  static SharedPreferences? _prefs;

  // ==================== KEYS - Хадгалах түлхүүрүүд ====================
  static const String _keyDarkMode = 'dark_mode'; // Dark mode идэвхтэй эсэх
  static const String _keyNotificationsEnabled =
      'notifications_enabled'; // Мэдэгдэл идэвхтэй эсэх
  static const String _keyFirstLaunch =
      'first_launch'; // Анх удаа нээж байгаа эсэх
  static const String _keyLastViewedCategory =
      'last_viewed_category'; // Сүүлд үзсэн категори
  static const String _keyGridView = 'grid_view'; // Grid харагдац эсэх
  static const String _keyLanguage = 'language'; // Хэл
  // init() - SharedPreferences эхлүүлэх
  // Заавал main() дээр эхлээд дуудах
  static Future<void> init() async {
    // SharedPreferences instance авах (singleton pattern)
    _prefs = await SharedPreferences.getInstance();
  }

  // prefs getter - SharedPreferences instance авах
  // Null check хийж эхлүүлээгүй бол алдаа өгөх
  static SharedPreferences get prefs {
    // _prefs null бол эхлүүлээгүй гэсэн үг
    if (_prefs == null) {
      throw Exception('PreferencesService not initialized. Call init() first.');
    }
    // Null биш гэдгийг баталгаажуулах (!)
    return _prefs!;
  }

  // isDarkMode getter - Dark mode идэвхтэй эсэх
  static bool get isDarkMode => prefs.getBool(_keyDarkMode) ?? false; // null бол false
  // setDarkMode() - Dark mode тохируулах
  static Future<void> setDarkMode(bool value) async {
    await prefs.setBool(_keyDarkMode, value); // Bool утга хадгалах
  }

  // notificationsEnabled getter - Мэдэгдэл идэвхтэй эсэх
  static bool get notificationsEnabled =>
      prefs.getBool(_keyNotificationsEnabled) ?? true; // null бол true (default)

  // setNotificationsEnabled() - Мэдэгдэл тохируулах
  static Future<void> setNotificationsEnabled(bool value) async {
    await prefs.setBool(_keyNotificationsEnabled, value); // Bool утга хадгалах
  }

  // isFirstLaunch getter - Анх удаа нээж байгаа эсэх
  static bool get isFirstLaunch => prefs.getBool(_keyFirstLaunch) ?? true; // null бол true
  // setFirstLaunch() - Анх удаа нээсэн эсэхийг тохируулах
  static Future<void> setFirstLaunch(bool value) async {
    await prefs.setBool(_keyFirstLaunch, value); // Bool утга хадгалах
  }

  // lastViewedCategory getter - Сүүлд үзсэн категори
  static String? get lastViewedCategory =>
      prefs.getString(_keyLastViewedCategory); // String эсвэл null

  // setLastViewedCategory() - Сүүлд үзсэн категори хадгалах
  static Future<void> setLastViewedCategory(String category) async {
    await prefs.setString(_keyLastViewedCategory, category); // String утга хадгалах
  }

  // isGridView getter - Grid харагдац эсэх
  static bool get isGridView => prefs.getBool(_keyGridView) ?? true; // null бол true

  // setGridView() - Grid харагдац тохируулах
  static Future<void> setGridView(bool value) async {
    await prefs.setBool(_keyGridView, value); // Bool утга хадгалах
  }

  // language getter - Хэл
  static String get language => prefs.getString(_keyLanguage) ?? 'mn'; // null бол 'mn' (Монгол)

  // setLanguage() - Хэл тохируулах
  static Future<void> setLanguage(String value) async {
    await prefs.setString(_keyLanguage, value); // String утга хадгалах
  }

  // clearAll() - Бүх тохиргоог устгах
  static Future<void> clearAll() async {
    await prefs.clear(); // Бүх key-value хосыг устгах
  }
}
