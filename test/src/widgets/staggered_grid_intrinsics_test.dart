import 'package:flutter/widgets.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget buildGrid({
    AxisDirection? axisDirection,
    double spacing = 0,
    List<Widget>? children,
  }) {
    return StaggeredGrid.count(
      crossAxisCount: 2,
      mainAxisSpacing: spacing,
      crossAxisSpacing: spacing,
      axisDirection: axisDirection,
      children: children ??
          const [
            StaggeredGridTile.count(
              crossAxisCellCount: 2,
              mainAxisCellCount: 1,
              child: SizedBox(key: ValueKey('count')),
            ),
            StaggeredGridTile.extent(
              crossAxisCellCount: 1,
              mainAxisExtent: 30,
              child: SizedBox(key: ValueKey('extent')),
            ),
            StaggeredGridTile.fit(
              crossAxisCellCount: 1,
              child: SizedBox(key: ValueKey('fit'), width: 70, height: 70),
            ),
          ],
    );
  }

  Future<void> pump(WidgetTester tester, Widget child) {
    return tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Align(alignment: Alignment.topLeft, child: child),
      ),
    );
  }

  RenderBox gridOf(WidgetTester tester) =>
      tester.renderObject<RenderBox>(find.byType(StaggeredGrid));

  testWidgets('has its real height in an IntrinsicHeight', (tester) async {
    await pump(
      tester,
      SizedBox(width: 200, child: IntrinsicHeight(child: buildGrid())),
    );

    // 100 for the first row, then the tallest of 30 and 70.
    expect(tester.getSize(find.byType(StaggeredGrid)), const Size(200, 170));
  });

  testWidgets('takes the spacing into account in its intrinsic height',
      (tester) async {
    await pump(
      tester,
      SizedBox(
        width: 210,
        child: IntrinsicHeight(child: buildGrid(spacing: 10)),
      ),
    );
    final intrinsicSize = tester.getSize(find.byType(StaggeredGrid));

    await pump(tester, SizedBox(width: 210, child: buildGrid(spacing: 10)));

    expect(intrinsicSize, const Size(210, 180));
    expect(tester.getSize(find.byType(StaggeredGrid)), intrinsicSize);
  });

  testWidgets('has its real width in an IntrinsicWidth when it is horizontal',
      (tester) async {
    await pump(
      tester,
      SizedBox(
        height: 200,
        child: IntrinsicWidth(
          child: buildGrid(axisDirection: AxisDirection.right),
        ),
      ),
    );

    expect(tester.getSize(find.byType(StaggeredGrid)), const Size(170, 200));
  });

  testWidgets('has finite intrinsic sizes without constraints', (tester) async {
    await pump(tester, SizedBox(width: 200, child: buildGrid()));
    final grid = gridOf(tester);

    expect(grid.getMinIntrinsicHeight(double.infinity), 0);
    expect(grid.getMaxIntrinsicHeight(double.infinity), 0);
    expect(grid.getMinIntrinsicHeight(0).isFinite, isTrue);
  });

  testWidgets('has an intrinsic height without children', (tester) async {
    await pump(
      tester,
      SizedBox(
        width: 200,
        child: IntrinsicHeight(child: buildGrid(children: const [])),
      ),
    );

    expect(tester.getSize(find.byType(StaggeredGrid)), const Size(200, 0));
  });

  testWidgets('supports dry layout with tiles fitting their content',
      (tester) async {
    await pump(tester, SizedBox(width: 200, child: buildGrid()));
    final grid = gridOf(tester);

    expect(
      grid.getDryLayout(const BoxConstraints(maxWidth: 200)),
      grid.size,
    );
    expect(
      grid.getDryLayout(const BoxConstraints(maxWidth: 400)),
      const Size(400, 270),
    );
  });

  for (final axisDirection in AxisDirection.values) {
    testWidgets('dry layout does not move the tiles, $axisDirection',
        (tester) async {
      await pump(
        tester,
        SizedBox(
          width: 200,
          height: 200,
          child: buildGrid(axisDirection: axisDirection),
        ),
      );
      final grid = gridOf(tester);
      List<Rect> rects() => [
            for (final key in ['count', 'extent', 'fit'])
              tester.getRect(find.byKey(ValueKey(key))),
          ];
      final before = rects();

      grid.getDryLayout(const BoxConstraints(maxWidth: 80, maxHeight: 80));
      grid.getMaxIntrinsicHeight(80);
      grid.getMaxIntrinsicWidth(80);

      expect(rects(), before);
    });
  }
}
