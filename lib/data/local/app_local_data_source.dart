

import 'package:vendeex_mobile_app/data/local/local_data_source.dart';
import 'package:vendeex_mobile_app/data/storage/storage.dart';
import 'package:vendeex_mobile_app/di/service_locator.dart';

class AppLocalDataSource implements LocalDataSource {
  static final storage = serviceLocator<Storage>();

  @override
  String? getAuthToken() => storage.getAuthToken();

  @override
  void saveAuthToken(String token) => storage.saveAuthToken(token);

  @override
  String getLanguage() => storage.getLanguage();

  @override
  void saveLanguage(String lang) => storage.saveLanguage(lang);


  @override
  void clearAuth() => storage.clearAuth();

  @override
  String getProfileUser() => storage.getProfileUser();

  @override
  void saveProfileUser(String profile) => storage.saveProfileUser(profile);

  @override
  String? getAccessToken() => storage.getAccessToken();

  @override
  String? getRefreshToken() => storage.getRefreshToken();

  @override
  void saveAccessToken(String token) => storage.saveAccessToken(token);

  @override
  void saveRefreshToken(String token) => storage.saveRefreshToken(token);


}
