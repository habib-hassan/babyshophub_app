import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/address_model.dart';

class AddressService {
  static const String baseUrl = 'http://192.168.100.46:8000/api';

  // ✅ Get User Addresses
  Future<List<AddressModel>> getUserAddresses(String token) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/my-addresses'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        if (data['status'] == true) {
          final List addresses = data['addresses'] ?? []; // ✅ FIX
          return addresses
              .map((addr) => AddressModel.fromJson(addr))
              .toList();
        }
      }

      return [];
    } catch (e) {
      throw Exception('Failed to load addresses');
    }
  }

  // ✅ Add Address
  Future<Map<String, dynamic>> addAddress(
      AddressModel address,
      String token,
      ) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/address'),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: json.encode(address.toJson()),
      );

      final data = json.decode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        return {
          'success': true,
          'message': data['message'],
        };
      }

      return {
        'success': false,
        'message': data['message'],
      };
    } catch (e) {
      return {'success': false, 'message': 'Network error'};
    }
  }

  // ✅ Update Address (URL FIX)
  Future<Map<String, dynamic>> updateAddress(
      int addressId,
      AddressModel address,
      String token,
      ) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/address/$addressId'), // ✅ FIX
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: json.encode(address.toJson()),
      );

      final data = json.decode(response.body);

      return {
        'success': response.statusCode == 200,
        'message': data['message'],
      };
    } catch (e) {
      return {'success': false, 'message': 'Update error'};
    }
  }

  // ✅ Delete Address (URL FIX)
  Future<Map<String, dynamic>> deleteAddress(
      int addressId,
      String token,
      ) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/address/$addressId'), // ✅ FIX
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      final data = json.decode(response.body);

      return {
        'success': response.statusCode == 200,
        'message': data['message'],
      };
    } catch (e) {
      return {'success': false, 'message': 'Delete error'};
    }
  }

  // ✅ Set Default Address (URL FIX)
  Future<Map<String, dynamic>> setDefaultAddress(
      int addressId,
      String token,
      ) async {
    try {
      final response = await http.patch(
        Uri.parse('$baseUrl/address/$addressId/default'), // ✅ FIX
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      final data = json.decode(response.body);

      return {
        'success': response.statusCode == 200,
        'message': data['message'],
      };
    } catch (e) {
      return {'success': false, 'message': 'Default error'};
    }
  }
}
