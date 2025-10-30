import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/UserModel.dart';

class UserController {
  User? user;

  // Verify OTP and fetch full user details
  Future<bool> verifyOtp(String phone, String otp) async {
    try {
      final response = await http.post(
        Uri.parse('https://staging.egovmz.in/api/bio/verify-otp'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'userId': phone, 'otp': otp}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data['status'] == 200 && data['data'] != null) {
          // Parse full user object
          user = User.fromJson(data['data']);
          return true;
        }
      }
      return false;
    } catch (e) {
      print("API Error: $e");
      return false;
    }
  }

  // Optional: resend OTP
  Future<bool> resendOtp(String phone) async {
    try {
      final response = await http.post(
        Uri.parse('https://staging.egovmz.in/api/bio/send-otp'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'userId': phone}),
      );

      final data = jsonDecode(response.body);
      print("OTP resend response: ${data['message']}");
      return response.statusCode == 200;
    } catch (e) {
      print("OTP resend error: $e");
      return false;
    }
  }
}
