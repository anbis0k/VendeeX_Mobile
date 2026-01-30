
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vendeex_mobile_app/data/storage/storage.dart';
import 'package:vendeex_mobile_app/di/service_locator.dart';

class AppStorage implements Storage {
  static final SharedPreferences _preferences =
      serviceLocator<SharedPreferences>();

  final String _basicAuthKey = "basic_auth_key";
  final String _prefSelectedLanguage = "pref_selected_language";
  final String _isUserRegister = "is_user_register";
  final String _userData = "user_data";
  final String _profileUser = "profile_user";
  final String _accessKey = "access_auth_key";
  final String _refreshKey = "refresh_auth_key";

  @override
   String?  getAuthToken() {
    final String? token = _preferences.getString(_basicAuthKey);
    return token;
  }

  @override
  void saveAuthToken(String token) {
    _preferences.setString(_basicAuthKey, token);
  }

  @override
  String getLanguage() {
    final String? lang = _preferences.getString(_prefSelectedLanguage);
    return (lang!=null)?lang:'';
//    return lang != null
//        ? lang
//        : Constants.app_lang;
  }

  @override
  void saveLanguage(String lang) {
    _preferences.setString(_prefSelectedLanguage, lang);
  }

  @override
  bool getTypeUSer() {
    final bool? type = _preferences.getBool(_isUserRegister);
    return type != null
    ? type
    : false;
  }

  @override
  void saveTypeUser(bool type) {
    _preferences.setBool(_isUserRegister, type);
  }

  @override
  void clearAuth() {
    _preferences.remove(_refreshKey);
    _preferences.remove(_basicAuthKey);
    _preferences.remove(_accessKey);
    _preferences.remove(_userData);
  }

  @override
  String? getUserData() {
    return _preferences.getString(_userData);
  }

  @override
  void saveUserData(String userData) {
    _preferences.setString(_userData, userData);
  }



  @override
  String getProfileUser() {
    final String? profile = _preferences.getString(_profileUser);
    return profile??'';
  }

  @override
  void saveProfileUser(String profile) {
    _preferences.setString(_profileUser, profile);
  }

  @override
  String? getAccessToken() {
    final String? token = _preferences.getString(_accessKey);
    return token;
  }

  @override
  String? getRefreshToken() {
    final String? token = _preferences.getString(_refreshKey);
    return token;
  }

  @override
  void saveAccessToken(String token) {
    _preferences.setString(_accessKey, token);
  }

  @override
  void saveRefreshToken(String token) {
    _preferences.setString(_refreshKey, token);
  }
}
