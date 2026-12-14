class AddressModel {
  const AddressModel({
    required this.id,
    required this.userId,
    required this.label,
    required this.recipientName,
    required this.phone,
    required this.provinceCode,
    required this.cityCode,
    required this.districtCode,
    required this.postalCode,
    this.rajaongkirDistrictId,
    required this.addressDetail,
    required this.isDefault,
    this.createdAt,
    this.updatedAt,
  });

  final int id;
  final int userId;
  final String label;
  final String recipientName;
  final String phone;
  final String provinceCode;
  final String cityCode;
  final String districtCode;
  final String postalCode;
  final int? rajaongkirDistrictId;
  final String addressDetail;
  final bool isDefault;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  factory AddressModel.fromJson(Map<String, dynamic> json) {
    return AddressModel(
      id: _toInt(json['id']) ?? 0,
      userId: _toInt(json['user_id']) ?? 0,
      label: json['label']?.toString() ?? '',
      recipientName: json['recipient_name']?.toString() ?? '',
      phone: json['phone']?.toString() ?? '',
      provinceCode: json['province_code']?.toString() ?? '',
      cityCode: json['city_code']?.toString() ?? '',
      districtCode: json['district_code']?.toString() ?? '',
      postalCode: json['postal_code']?.toString() ?? '',
      rajaongkirDistrictId: _toInt(json['rajaongkir_district_id']),
      addressDetail: json['address_detail']?.toString() ?? '',
      isDefault: _toBool(json['is_default']),
      createdAt: _toDateTime(json['created_at']),
      updatedAt: _toDateTime(json['updated_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'label': label,
      'recipient_name': recipientName,
      'phone': phone,
      'province_code': provinceCode,
      'city_code': cityCode,
      'district_code': districtCode,
      'postal_code': postalCode,
      'rajaongkir_district_id': rajaongkirDistrictId,
      'address_detail': addressDetail,
      'is_default': isDefault,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  static int? _toInt(dynamic value) {
    if (value is int) return value;
    return int.tryParse(value?.toString() ?? '');
  }

  static bool _toBool(dynamic value) {
    return value == true || value == 1 || value?.toString() == '1';
  }

  static DateTime? _toDateTime(dynamic value) {
    if (value == null) return null;
    return DateTime.tryParse(value.toString());
  }
}

class DistrictModel {
  const DistrictModel({
    required this.id,
    required this.name,
    required this.zipCode,
    required this.provinceCode,
    required this.cityCode,
    required this.districtCode,
  });

  final int id;
  final String name;
  final String zipCode;
  final String provinceCode;
  final String cityCode;
  final String districtCode;

  factory DistrictModel.fromJson(Map<String, dynamic> json) {
    final id = int.tryParse(json['id']?.toString() ?? '') ?? 0;
    final idCode = id.toString();
    final derivedProvinceCode = idCode.length >= 2
        ? idCode.substring(0, 2)
        : '';
    final derivedCityCode = idCode.length >= 4 ? idCode.substring(0, 4) : '';

    return DistrictModel(
      id: id,
      name: json['name']?.toString() ?? '',
      zipCode: json['zip_code']?.toString() ?? '',
      provinceCode: json['province_code']?.toString() ?? derivedProvinceCode,
      cityCode: json['city_code']?.toString() ?? derivedCityCode,
      districtCode: json['district_code']?.toString() ?? idCode,
    );
  }

  @override
  String toString() => zipCode.isEmpty ? name : '$name ($zipCode)';
}
