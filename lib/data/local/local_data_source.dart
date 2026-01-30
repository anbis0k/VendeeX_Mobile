abstract class LocalDataSource {
  void saveAuthToken(String token);
  String? getAuthToken();
  void saveAccessToken(String token);
  String? getAccessToken();
  void saveRefreshToken(String token);
  String? getRefreshToken();
  void saveLanguage(String lang);
  String getLanguage();
  void clearAuth();
  void saveProfileUser(String profile);
  String getProfileUser();
}