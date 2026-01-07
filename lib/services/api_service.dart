import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/user_model.dart';

class ApiService {
  /// ⚠️ SESUAIKAN DENGAN IP LAPTOP
  static const String baseUrl = "http://192.168.1.4:3000";

  /// ================= SIGN UP =================
  static Future<UserModel?> signup(UserModel user) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/signup"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(user.toJson()),
      );

      print("SIGNUP STATUS: ${response.statusCode}");
      print("SIGNUP BODY: ${response.body}");

      if (response.statusCode == 200 || response.statusCode == 201) {
        final json = jsonDecode(response.body);

        if (json["success"] == true) {
          return UserModel.fromJson(json["user"]);
        }
      }
    } catch (e) {
      print("Signup error: $e");
    }
    return null;
  }

  /// ================= GET LAST USER =================
  static Future<UserModel?> getLastUser() async {
    try {
      final response = await http.get(
        Uri.parse("$baseUrl/user"),
      );

      print("GET USER STATUS: ${response.statusCode}");
      print("GET USER BODY: ${response.body}");

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);

        if (json["success"] == true) {
          return UserModel.fromJson(json["user"]);
        }
      }
    } catch (e) {
      print("Get user error: $e");
    }
    return null;
  }

  /// ================= SUBMIT ATTENDANCE =================
  static Future<bool> submitAttendance({
    required String userId,
    required String location,
    required double latitude,
    required double longitude,
  }) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/attendance"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "id": userId,
          "location": location,
          "latitude": latitude,
          "longitude": longitude,
          "time": DateTime.now().toIso8601String(),
        }),
      );

      print("ATTENDANCE STATUS: ${response.statusCode}");
      print("ATTENDANCE BODY: ${response.body}");

      if (response.statusCode == 200 || response.statusCode == 201) {
        final json = jsonDecode(response.body);
        return json["success"] == true;
      }
    } catch (e) {
      print("Attendance error: $e");
    }
    return false;
  }

  /// ================= GET ALL ATTENDANCES =================
  static Future<List<dynamic>> getAttendances() async {
    try {
      final response = await http.get(
        Uri.parse("$baseUrl/attendance"),
      );

      print("GET ATTENDANCES STATUS: ${response.statusCode}");
      print("GET ATTENDANCES BODY: ${response.body}");

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);

        if (json["success"] == true) {
          return json["data"] as List<dynamic>;
        }
      }
    } catch (e) {
      print("Get attendance error: $e");
    }
    return [];
  }

  /// ================= GET ATTENDANCE BY USER =================
  static Future<List<dynamic>> getAttendanceByUser(String userId) async {
    try {
      final response = await http.get(
        Uri.parse("$baseUrl/attendance/$userId"),
      );

      print("GET ATTENDANCE BY USER STATUS: ${response.statusCode}");
      print("GET ATTENDANCE BY USER BODY: ${response.body}");

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);

        if (json["success"] == true) {
          return json["data"] as List<dynamic>;
        }
      }
    } catch (e) {
      print("Get attendance by user error: $e");
    }
    return [];
  }
}
