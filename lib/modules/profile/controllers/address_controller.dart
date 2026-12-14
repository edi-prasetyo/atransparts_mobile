import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/services/network_service.dart';
import '../models/address_model.dart';

final addressControllerProvider = Provider<AddressController>((ref) {
  return AddressController(ref.watch(dioProvider));
});

final addressListProvider = FutureProvider<List<AddressModel>>((ref) {
  return ref.watch(addressControllerProvider).fetchAddresses();
});

class AddressController {
  AddressController(this._dio);

  final Dio _dio;

  Future<List<AddressModel>> fetchAddresses() async {
    final response = await _dio.get('/customer-addresses');
    final responseData = response.data;

    if (responseData is! Map) {
      throw const FormatException(
        'Response alamat tidak memiliki struktur yang valid.',
      );
    }

    final rawAddresses = responseData['data'];
    if (rawAddresses is! List) {
      throw const FormatException(
        'Response alamat tidak memiliki daftar data yang valid.',
      );
    }

    return rawAddresses.map((address) {
      if (address is! Map) {
        throw const FormatException(
          'Response alamat memiliki item yang tidak valid.',
        );
      }
      return AddressModel.fromJson(Map<String, dynamic>.from(address));
    }).toList();
  }

  Future<List<DistrictModel>> searchDistrict(String query) async {
    final normalizedQuery = query.trim();
    if (normalizedQuery.isEmpty) return [];

    final response = await _dio.get(
      '/customer-addresses/search-district',
      queryParameters: {'q': normalizedQuery},
    );
    final responseData = response.data;

    if (responseData is! Map || responseData['results'] is! List) {
      throw const FormatException('Response pencarian kecamatan tidak valid.');
    }

    return (responseData['results'] as List).map((district) {
      if (district is! Map) {
        throw const FormatException(
          'Response pencarian kecamatan memiliki item yang tidak valid.',
        );
      }
      return DistrictModel.fromJson(Map<String, dynamic>.from(district));
    }).toList();
  }

  Future<void> createAddress({
    required String label,
    required String recipientName,
    required String phone,
    required String provinceCode,
    required String cityCode,
    required String districtCode,
    required String postalCode,
    required String addressDetail,
    required int rajaongkirDistrictId,
    required bool isDefault,
  }) async {
    await _dio.post(
      '/customer-addresses',
      data: {
        'label': label,
        'recipient_name': recipientName,
        'phone': phone,
        'province_code': provinceCode,
        'city_code': cityCode,
        'district_code': districtCode,
        'postal_code': postalCode,
        'address_detail': addressDetail,
        'rajaongkir_district_id': rajaongkirDistrictId,
        'is_default': isDefault,
      },
    );
  }

  Future<void> setDefaultAddress(int id) async {
    await _dio.put('/customer-addresses/$id', data: {'is_default': true});
  }
}
