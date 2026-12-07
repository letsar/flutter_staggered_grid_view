import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:flutter_test/flutter_test.dart';

Future<ScrollPosition> pumpGrid(
  WidgetTester tester, {
  required double leadingExtent,
  required double initialScrollOffset,
}) async {
  final controller = ScrollController(initialScrollOffset: initialScrollOffset);
  addTearDown(controller.dispose);
  await tester.pumpWidget(
    MaterialApp(
      home: CustomScrollView(
        controller: controller,
        slivers: [
          SliverToBoxAdapter(child: SizedBox(height: leadingExtent)),
          SliverMasonryGrid.count(
            crossAxisCount: 2,
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            childCount: 400,
            itemBuilder: (context, index) =>
                SizedBox(height: 120.0 + (index % 3) * 40),
          ),
        ],
      ),
    ),
  );
  return controller.position;
}

void main() {
  testWidgets('restored offset with fractional leading extent settles',
      (tester) async {
    final position = await pumpGrid(
      tester,
      leadingExtent: 8.186373626373626,
      initialScrollOffset: 7447.226310376524,
    );
    final exception = tester.takeException();
    expect(exception, isNull, reason: '$exception');
    expect(position.hasContentDimensions, isTrue);
  });

  testWidgets('same offset with integral leading extent settles',
      (tester) async {
    final position = await pumpGrid(
      tester,
      leadingExtent: 8.0,
      initialScrollOffset: 7447.226310376524,
    );
    expect(tester.takeException(), isNull);
    expect(position.hasContentDimensions, isTrue);
  });
}
