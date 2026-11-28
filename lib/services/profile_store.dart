import 'package:shared_preferences/shared_preferences.dart';
import '../models/emergency_profile.dart';

class ProfileStore {
  static const String _keyProfile = 'emergency_profile';

  static Future<bool> saveProfile(EmergencyProfile profile) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.setString(_keyProfile, profile.toJson());
  }

  static Future<EmergencyProfile?> getProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_keyProfile);
    if (jsonString == null || jsonString.isEmpty) {
      return null;
    }
    try {
      return EmergencyProfile.fromJson(jsonString);
    } catch (e) {
      return null;
    }
  }

  static Future<bool> hasProfile() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.containsKey(_keyProfile);
  }

  static Future<bool> clearProfile() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.remove(_keyProfile);
  }
}
