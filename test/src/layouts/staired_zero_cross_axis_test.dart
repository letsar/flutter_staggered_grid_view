import 'package:flutter/rendering.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:flutter_test/flutter_test.dart';

SliverConstraints _constraints({required double crossAxisExtent}) {
  return SliverConstraints(
    axisDirection: AxisDirection.down,
    growthDirection: GrowthDirection.forward,
    userScrollDirection: ScrollDirection.idle,
    scrollOffset: 100,
    precedingScrollExtent: 0,
    overlap: 0,
    remainingPaintExtent: 300,
    crossAxisExtent: crossAxisExtent,
    crossAxisDirection: AxisDirection.right,
    viewportMainAxisExtent: 300,
    remainingCacheExtent: 600,
    cacheOrigin: 0,
  );
}

void main() {
  // Regression test for #361.
  test('getMinChildIndexForScrollOffset survives a zero cross axis extent', () {
    final delegate = SliverStairedGridDelegate(
      pattern: const [
        StairedGridTile(1.0, 10 / 6),
        StairedGridTile(1.0, 10 / 6),
        StairedGridTile(0.5, 1),
        StairedGridTile(0.5, 1),
      ],
    );
    final layout = delegate.getLayout(_constraints(crossAxisExtent: 0));
    expect(layout.getMinChildIndexForScrollOffset(100), 0);
    expect(layout.getMaxChildIndexForScrollOffset(100), isNonNegative);
  });

  test('getMinChildIndexForScrollOffset is correct at a real extent', () {
    final delegate = SliverStairedGridDelegate(
      pattern: const [
        StairedGridTile(1.0, 10 / 6),
        StairedGridTile(1.0, 10 / 6),
        StairedGridTile(0.5, 1),
        StairedGridTile(0.5, 1),
      ],
    );
    final layout = delegate.getLayout(_constraints(crossAxisExtent: 411.43));
    expect(layout.getMinChildIndexForScrollOffset(0), 0);
    expect(layout.getMinChildIndexForScrollOffset(100), isNonNegative);
  });
}
