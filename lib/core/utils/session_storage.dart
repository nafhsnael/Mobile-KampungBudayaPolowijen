import 'package:shared_preferences/shared_preferences.dart';

abstract final class SessionStorage {
  static const _isLoggedInKey = 'isLoggedIn';
  static const _userNameKey = 'userName';
  static const _emailKey = 'userEmail';
  static const _accessTokenKey = 'accessToken';

  static Future<bool> isLoggedIn() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getBool(_isLoggedInKey) ?? false;
  }

  static Future<String?> getUserName() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getString(_userNameKey);
  }

  static Future<String?> getEmail() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getString(_emailKey);
  }

  static Future<String?> getAccessToken() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getString(_accessTokenKey);
  }

  static Future<bool> saveSession(
    String userName, {
    required String email,
    required String accessToken,
  }) async {
    final nameSaved = await updateUserName(userName);
    if (!nameSaved) {
      return false;
    }
    final preferences = await SharedPreferences.getInstance();
    final emailSaved = await preferences.setString(_emailKey, email);
    final tokenSaved = await preferences.setString(_accessTokenKey, accessToken);
    final loginSaved = await preferences.setBool(_isLoggedInKey, true);
    return emailSaved && tokenSaved && loginSaved;
  }

  static Future<bool> updateUserName(String userName) async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.setString(_userNameKey, userName);
  }

  static Future<bool> clearSession() async {
    final preferences = await SharedPreferences.getInstance();
    final loginRemoved = await preferences.remove(_isLoggedInKey);
    final nameRemoved = await preferences.remove(_userNameKey);
    final emailRemoved = await preferences.remove(_emailKey);
    final tokenRemoved = await preferences.remove(_accessTokenKey);
    return loginRemoved && nameRemoved && emailRemoved && tokenRemoved;
  }
}
