import 'package:flutter_test/flutter_test.dart';

import 'package:atransparts/modules/categories/models/category_model.dart';

void main() {
  test('parses category hierarchy and pagination metadata', () {
    final page = CategoryPageResponse.fromJson({
      'data': [
        {
          'id': 2,
          'parent_id': 1,
          'name': 'Kampas Rem Depan',
          'icon_url': null,
          'slug': 'kampas-rem-depan',
          'is_active': true,
          'parent': {
            'id': 1,
            'name': 'Sistem Pengereman',
            'icon_url': null,
            'slug': 'sistem-pengereman',
          },
          'children_count': 0,
          'products_count': 2,
          'created_at': '2026-11-27T16:42:23.000000Z',
          'updated_at': '2026-11-27T16:42:23.000000Z',
        },
      ],
      'links': {'next': 'http://localhost/api/product-categories?page=2'},
      'meta': {'current_page': 1, 'last_page': 2, 'total': 20},
    });

    expect(page.data, hasLength(1));
    expect(page.data.single.parent?.name, 'Sistem Pengereman');
    expect(page.data.single.parentId, 1);
    expect(page.data.single.productsCount, 2);
    expect(page.currentPage, 1);
    expect(page.lastPage, 2);
    expect(page.total, 20);
    expect(page.hasNextPage, isTrue);
  });
}
