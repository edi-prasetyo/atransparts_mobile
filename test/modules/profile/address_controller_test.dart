import 'dart:convert';
import 'dart:typed_data';

import 'package:atransparts/core/services/network_service.dart';
import 'package:atransparts/modules/profile/controllers/address_controller.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('loads customer addresses from the API response', () async {
    final requestPaths = <String>[];
    final dio = Dio(BaseOptions(baseUrl: 'https://example.test/api'));
    dio.httpClientAdapter = _StaticAdapter((options) {
      requestPaths.add(options.path);
      return _jsonResponse({
        'data': [
          {
            'id': 1,
            'user_id': 4,
            'label': 'Rumah',
            'recipient_name': 'Budi Santoso',
            'phone': '081288889999',
            'province_code': '31',
            'city_code': '3174',
            'district_code': '3174040',
            'postal_code': '12430',
            'rajaongkir_district_id': null,
            'address_detail':
                'Jl. Fatmawati Raya No. 45, Cilandak, Jakarta Selatan',
            'is_default': true,
            'created_at': '2026-12-14T15:46:50.000000Z',
            'updated_at': '2026-12-14T15:46:50.000000Z',
          },
        ],
      });
    });

    final container = ProviderContainer(
      overrides: [dioProvider.overrideWithValue(dio)],
    );
    addTearDown(container.dispose);

    final addresses = await container.read(addressListProvider.future);

    expect(addresses, hasLength(1));
    expect(requestPaths, ['/customer-addresses']);
    expect(addresses.single.id, 1);
    expect(addresses.single.label, 'Rumah');
    expect(addresses.single.recipientName, 'Budi Santoso');
    expect(addresses.single.provinceCode, '31');
    expect(addresses.single.isDefault, isTrue);
  });

  test('searches districts and creates an address', () async {
    final requestPaths = <String>[];
    final queryParameters = <String, dynamic>{};
    Map<String, dynamic>? createBody;
    final dio = Dio(BaseOptions(baseUrl: 'https://example.test/api'));
    dio.httpClientAdapter = _StaticAdapter((options) {
      requestPaths.add(options.path);
      if (options.path.endsWith('/search-district')) {
        queryParameters.addAll(options.queryParameters);
        return _jsonResponse({
          'results': [
            {'id': 3171010, 'name': 'Cilandak', 'zip_code': '12430'},
          ],
        });
      }

      createBody = _requestBody(options);
      return _jsonResponse({'data': {}}, statusCode: 201);
    });

    final container = ProviderContainer(
      overrides: [dioProvider.overrideWithValue(dio)],
    );
    addTearDown(container.dispose);
    final controller = container.read(addressControllerProvider);

    final districts = await controller.searchDistrict('cilandak');
    await controller.createAddress(
      label: 'Rumah',
      recipientName: 'Budi',
      phone: '081234567890',
      provinceCode: districts.single.provinceCode,
      cityCode: districts.single.cityCode,
      districtCode: districts.single.districtCode,
      postalCode: districts.single.zipCode,
      addressDetail: 'Jl. Contoh No. 1',
      rajaongkirDistrictId: districts.single.id,
      isDefault: true,
    );

    expect(requestPaths, [
      '/customer-addresses/search-district',
      '/customer-addresses',
    ]);
    expect(queryParameters, {'q': 'cilandak'});
    expect(districts.single.id, 3171010);
    expect(districts.single.provinceCode, '31');
    expect(districts.single.cityCode, '3171');
    expect(districts.single.districtCode, '3171010');
    expect(districts.single.zipCode, '12430');
    expect(createBody, {
      'label': 'Rumah',
      'recipient_name': 'Budi',
      'phone': '081234567890',
      'province_code': '31',
      'city_code': '3171',
      'district_code': '3171010',
      'postal_code': '12430',
      'address_detail': 'Jl. Contoh No. 1',
      'rajaongkir_district_id': 3171010,
      'is_default': true,
    });
  });

  test('sets an address as default', () async {
    final requestPaths = <String>[];
    final requestMethods = <String>[];
    Map<String, dynamic>? requestBody;
    final dio = Dio(BaseOptions(baseUrl: 'https://example.test/api'));
    dio.httpClientAdapter = _StaticAdapter((options) {
      requestPaths.add(options.path);
      requestMethods.add(options.method);
      requestBody = _requestBody(options);
      return _jsonResponse({'data': {}});
    });

    final container = ProviderContainer(
      overrides: [dioProvider.overrideWithValue(dio)],
    );
    addTearDown(container.dispose);

    await container.read(addressControllerProvider).setDefaultAddress(1);

    expect(requestPaths, ['/customer-addresses/1']);
    expect(requestMethods, ['PUT']);
    expect(requestBody, {'is_default': true});
  });
}

Map<String, dynamic> _requestBody(RequestOptions options) {
  final data = options.data;
  if (data is String) return jsonDecode(data) as Map<String, dynamic>;
  return Map<String, dynamic>.from(data as Map);
}

ResponseBody _jsonResponse(Map<String, Object?> data, {int statusCode = 200}) {
  return ResponseBody.fromString(
    jsonEncode(data),
    statusCode,
    headers: {
      Headers.contentTypeHeader: ['application/json'],
    },
  );
}

class _StaticAdapter implements HttpClientAdapter {
  _StaticAdapter(this.respond);

  final ResponseBody Function(RequestOptions options) respond;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    return respond(options);
  }

  @override
  void close({bool force = false}) {}
}
