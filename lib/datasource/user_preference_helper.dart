import 'package:shared_preferences/shared_preferences.dart';

class UserPreferenceHelper {
  // 사용자 이름 키
  static const String _userNameKey = 'userName';
  static const String _userAgeKey = 'userAge';
  static const String _userGenderKey = 'userGender';
  static const String _userHeightKey = 'userHeight';

  /// 로컬 저장소에서 사용자 이름 로드
  static Future<String> loadUserName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_userNameKey) ?? '회원';
  }

  /// 로컬 저장소에 사용자 이름 저장
  static Future<void> saveUserName(String name) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userNameKey, name);
  }

  static Future<int> loadUserAge() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_userAgeKey) ?? 0;
  }

  static Future<void> saveUserAge(int age) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_userAgeKey, age);
  }

  static Future<bool> loadUserGender() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_userGenderKey) ?? false;
  }

  static Future<void> saveUserGender(bool gender) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_userGenderKey, gender);
  }

  static Future<int> loadUserHeight() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_userHeightKey) ?? 0;
  }

  static Future<void> saveUserHeight(int height) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_userHeightKey, height);
  }
}