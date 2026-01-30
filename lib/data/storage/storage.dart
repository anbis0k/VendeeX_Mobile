abstract class Storage {

  void saveAuthToken(String token);
  String? getAuthToken();
  void saveAccessToken(String token);
  String? getAccessToken();
  void saveRefreshToken(String token);
  String? getRefreshToken();

  void saveLanguage(String lang);
  String getLanguage();
  void saveTypeUser(bool type);
  bool getTypeUSer();
  void saveUserData(String userData);
  String? getUserData();

  void saveProfileUser(String profile);
  String getProfileUser();
  void clearAuth();
}