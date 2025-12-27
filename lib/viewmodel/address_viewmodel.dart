import 'package:flutter/foundation.dart';
import '../models/address_model.dart';
import '../services/address_service.dart';

class AddressViewModel with ChangeNotifier {
  final AddressService _addressService = AddressService();

  List<AddressModel> _addresses = [];
  bool _isLoading = false;
  String? _error;
  String? _successMessage;

  List<AddressModel> get addresses => _addresses;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String? get successMessage => _successMessage;

  AddressModel? get defaultAddress {
    try {
      return _addresses.firstWhere((a) => a.isDefault);
    } catch (_) {
      return _addresses.isNotEmpty ? _addresses.first : null;
    }
  }

  // ---------------- FETCH ----------------
  Future<void> fetchUserAddresses(String token) async {
    _startLoading();
    try {
      _addresses = await _addressService.getUserAddresses(token);
    } catch (_) {
      _error = 'Failed to load addresses';
    } finally {
      _stopLoading();
    }
  }

  // ---------------- ADD ----------------
  Future<bool> addAddress(AddressModel address, String token) async {
    _startLoading();
    try {
      final result = await _addressService.addAddress(address, token);

      if (result['success'] == true) {
        await fetchUserAddresses(token);
        _successMessage = result['message'];
        return true;
      }

      _error = _extractError(result);
      return false;
    } finally {
      _stopLoading();
    }
  }

  // ---------------- UPDATE ----------------
  Future<bool> updateAddress(
      int addressId,
      AddressModel address,
      String token,
      ) async {
    _startLoading();
    try {
      final result =
      await _addressService.updateAddress(addressId, address, token);

      if (result['success'] == true) {
        await fetchUserAddresses(token);
        _successMessage = result['message'];
        return true;
      }

      _error = _extractError(result);
      return false;
    } finally {
      _stopLoading();
    }
  }

  // ---------------- DELETE ----------------
  Future<bool> deleteAddress(int addressId, String token) async {
    _startLoading();
    try {
      final result =
      await _addressService.deleteAddress(addressId, token);

      if (result['success'] == true) {
        _addresses.removeWhere((a) => a.id == addressId);
        _successMessage = result['message'];
        notifyListeners();
        return true;
      }

      _error = result['message'];
      return false;
    } finally {
      _stopLoading();
    }
  }

  // ---------------- DEFAULT ----------------
  Future<bool> setDefaultAddress(int addressId, String token) async {
    _startLoading();
    try {
      final result =
      await _addressService.setDefaultAddress(addressId, token);

      if (result['success'] == true) {
        await fetchUserAddresses(token);
        _successMessage = result['message'];
        return true;
      }

      _error = result['message'];
      return false;
    } finally {
      _stopLoading();
    }
  }

  // ---------------- HELPERS ----------------
  void _startLoading() {
    _isLoading = true;
    _error = null;
    _successMessage = null;
    notifyListeners();
  }

  void _stopLoading() {
    _isLoading = false;
    notifyListeners();
  }

  String _extractError(Map<String, dynamic> result) {
    if (result['errors'] is Map) {
      final errors = result['errors'] as Map;
      return errors.values.first.first.toString();
    }
    return result['message'] ?? 'Something went wrong';
  }

  void clearMessages() {
    _error = null;
    _successMessage = null;
    notifyListeners();
  }

  AddressModel? findAddressById(int id) {
    try {
      return _addresses.firstWhere((a) => a.id == id);
    } catch (_) {
      return null;
    }
  }
}
