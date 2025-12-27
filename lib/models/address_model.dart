class AddressModel {
  final int id;
  final String name;   // full_name
  final String phone;  // phone
  final String addressLine1;
  final String? addressLine2;
  final String city;
  final String state;
  final String postalCode;
  final bool isDefault;

  AddressModel({
    required this.id,
    required this.name,
    required this.phone,
    required this.addressLine1,
    this.addressLine2,
    required this.city,
    required this.state,
    required this.postalCode,
    required this.isDefault,
  });

  // ✅ API → Flutter (Your API format)
  factory AddressModel.fromJson(Map<String, dynamic> json) {
    print('📦 Raw JSON received: $json'); // Debug log

    // Handle is_default field (could be int 0/1 or bool)
    bool isDefaultValue = false;
    final isDefaultField = json['is_default'];

    if (isDefaultField != null) {
      if (isDefaultField is bool) {
        isDefaultValue = isDefaultField;
      } else if (isDefaultField is int) {
        isDefaultValue = isDefaultField == 1;
      } else if (isDefaultField is String) {
        isDefaultValue = isDefaultField == '1' || isDefaultField.toLowerCase() == 'true';
      }
    }

    return AddressModel(
      id: json['id']?.toInt() ?? 0,
      name: json['full_name']?.toString() ?? 'Not Available',
      phone: json['phone']?.toString() ?? 'Not Available',
      addressLine1: json['address_line_1']?.toString() ?? '',
      addressLine2: json['address_line_2']?.toString(),
      city: json['city']?.toString() ?? '',
      state: json['state']?.toString() ?? '',
      postalCode: json['postal_code']?.toString() ?? '',
      isDefault: isDefaultValue,
    );
  }

  // ✅ Flutter → API (Your API expects these fields)
  Map<String, dynamic> toJson() {
    return {
      'full_name': name,
      'phone': phone,
      'address_line_1': addressLine1,
      'address_line_2': addressLine2,
      'city': city,
      'state': state,
      'postal_code': postalCode,
      'is_default': isDefault ? 1 : 0, // Send as int for MySQL
    };
  }

  // UI helper
  String get fullAddress {
    final parts = [
      addressLine1,
      if (addressLine2 != null && addressLine2!.isNotEmpty) addressLine2!,
      city,
      state,
      postalCode,
    ];
    return parts.where((e) => e.isNotEmpty).join(', ');
  }

  String get displayName {
    if (name.isNotEmpty && name != 'Not Available') {
      return name;
    }
    return 'Address $id';
  }

  @override
  String toString() {
    return 'AddressModel{id: $id, name: $name, isDefault: $isDefault}';
  }
}