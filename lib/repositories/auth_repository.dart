import '../services/api_service.dart';

class AuthRepository {
  final ApiService _apiService = ApiService();

  Future<Map<String, dynamic>> login(String email, String password) async {
    return await _apiService.post("/login", {
      "email": email,
      "password": password,
    });
  }

  Future<Map<String, dynamic>> register(
      String name, String email, String password, String confirmPassword) async {

    return await _apiService.post("/register", {
      "name": name,
      "email": email,
      "password": password,
      "password_confirmation": confirmPassword,
    });
  }

}
