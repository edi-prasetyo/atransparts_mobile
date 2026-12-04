import 'package:atransparts/modules/categories/controllers/category_controller.dart';
import 'package:atransparts/modules/categories/models/category_model.dart';
import 'package:atransparts/modules/categories/pages/category_page.dart';
import 'package:atransparts/modules/home/widgets/home_category_list.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

SparepartCategory _category(int id) {
  return SparepartCategory(
    id: id,
    name: 'Kategori $id',
    slug: 'kategori-$id',
    isActive: true,
    childrenCount: 0,
    sparepartsCount: 0,
  );
}

CategoryPageData _page({
  required int currentPage,
  required int lastPage,
  required List<SparepartCategory> categories,
  required bool hasNextPage,
}) {
  return CategoryPageData(
    categories: categories,
    currentPage: currentPage,
    lastPage: lastPage,
    total: 16,
    hasNextPage: hasNextPage,
  );
}

void main() {
  testWidgets('home categories use a three-column grid with Lainnya', (
    tester,
  ) async {
    final categories = List.generate(5, (index) => _category(index + 1));

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: HomeCategoryList(
            categories: categories,
            onTap: (_) {},
            onSeeAll: () {},
          ),
        ),
      ),
    );

    final grid = tester.widget<GridView>(find.byType(GridView));
    final delegate =
        grid.gridDelegate as SliverGridDelegateWithFixedCrossAxisCount;
    expect(delegate.crossAxisCount, 3);
    expect(find.text('Lainnya'), findsOneWidget);

    final firstRowY = tester.getCenter(find.text('Kategori 1')).dy;
    expect(tester.getCenter(find.text('Kategori 2')).dy, firstRowY);
    expect(tester.getCenter(find.text('Kategori 3')).dy, firstRowY);
    expect(
      tester.getCenter(find.text('Kategori 4')).dy,
      greaterThan(firstRowY),
    );
    expect(tester.getCenter(find.text('Lainnya')).dy, greaterThan(firstRowY));
  });

  testWidgets('category page fetches the next API page when scrolling', (
    tester,
  ) async {
    final firstPage = _page(
      currentPage: 1,
      lastPage: 2,
      categories: List.generate(15, (index) => _category(index + 1)),
      hasNextPage: true,
    );
    final secondPage = _page(
      currentPage: 2,
      lastPage: 2,
      categories: [_category(16)],
      hasNextPage: false,
    );
    var requestedSecondPage = false;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          categoryProvider(1).overrideWith((ref) async => firstPage),
          categoryProvider(2).overrideWith((ref) async {
            requestedSecondPage = true;
            return secondPage;
          }),
        ],
        child: const MaterialApp(home: CategoryPage()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Kategori 16'), findsNothing);
    await tester.drag(find.byType(ListView), const Offset(0, -1800));
    await tester.pumpAndSettle();
    expect(requestedSecondPage, isTrue);
    await tester.drag(find.byType(ListView), const Offset(0, -1800));
    await tester.pumpAndSettle();

    expect(find.text('Kategori 16'), findsOneWidget);
  });
}
