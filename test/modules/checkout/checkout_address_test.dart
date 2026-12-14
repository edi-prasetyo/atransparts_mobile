import 'package:atransparts/modules/checkout/models/checkout_model.dart';
import 'package:atransparts/modules/profile/models/address_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('maps a saved address to checkout address', () {
    final savedAddress = AddressModel(
      id: 1,
      userId: 4,
      label: 'Rumah',
      recipientName: 'Budi',
      phone: '081234567890',
      provinceCode: '31',
      cityCode: '3171',
      districtCode: '3171010',
      postalCode: '12430',
      rajaongkirDistrictId: 3171010,
      addressDetail: 'Jl. Contoh No. 1',
      isDefault: true,
    );

    final checkoutAddress = CheckoutAddress.fromSavedAddress(savedAddress);

    expect(checkoutAddress.recipientName, 'Budi');
    expect(checkoutAddress.phoneNumber, '081234567890');
    expect(checkoutAddress.address, 'Jl. Contoh No. 1');
    expect(checkoutAddress.city, '3171');
    expect(checkoutAddress.province, '31');
    expect(checkoutAddress.postalCode, '12430');
  });
}
