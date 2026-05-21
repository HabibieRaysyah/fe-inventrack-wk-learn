import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:inventory_apps/config/api_config.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  static Future<bool> login(String username, String password) async {
    final url = '${ApiConfig.baseUrl}/login';
    print('Menambak ke $url');
    print("data yang dikirim : username : $username, password : $password");
    try {
      final response = await http.post(
        Uri.parse(url),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"username": username, "password": password}),
      );
      print("Status Code dari server = ${response.statusCode}");
      print("Body dari server = ${response.body}");
      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = jsonDecode(response.body);
        final String token = responseData['data']['token'];
        final String name = responseData['data']['data']['name'];

        // penggunaa share preference
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString("token", token);
        await prefs.setString("name", name);
        return true;
      } else {
        return false;
      }
    } catch (err) {
      print("error login $err");
      return false;
    }
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove("token");
    await prefs.remove("name");
    print("Data berhasil di hapus");
  }
}
