import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget app(Widget child, {double width = 100, double height = 100}) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Align(
        alignment: Alignment.topLeft,
        child: SizedBox(width: width, height: height, child: child),
      ),
    );
  }

  Widget? item(BuildContext context, int index) {
    return index < 6 ? SizedBox(height: 50, child: Text('$index')) : null;
  }

  group('keep alives and repaint boundaries', () {
    Finder inGrid(Type type) => find.descendant(
          of: find.byType(SliverList),
          matching: find.byType(type),
        );

    testWidgets('are added by default', (tester) async {
      await tester.pumpWidget(
        app(
          AlignedGridView.count(
            crossAxisCount: 2,
            itemCount: 2,
            itemBuilder: item,
          ),
        ),
      );

      expect(inGrid(AutomaticKeepAlive), findsWidgets);
      expect(inGrid(RepaintBoundary), findsWidgets);
    });

    testWidgets('are not added when they are disabled', (tester) async {
      for (final grid in [
        AlignedGridView.count(
          crossAxisCount: 2,
          itemCount: 2,
          addAutomaticKeepAlives: false,
          addRepaintBoundaries: false,
          itemBuilder: item,
        ),
        AlignedGridView.extent(
          maxCrossAxisExtent: 50,
          itemCount: 2,
          addAutomaticKeepAlives: false,
          addRepaintBoundaries: false,
          itemBuilder: item,
        ),
      ]) {
        await tester.pumpWidget(app(grid));

        expect(inGrid(AutomaticKeepAlive), findsNothing);
        expect(inGrid(RepaintBoundary), findsNothing);
      }
    });

    testWidgets('an item can still keep itself alive', (tester) async {
      final controller = ScrollController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        app(
          AlignedGridView.count(
            controller: controller,
            crossAxisCount: 2,
            itemCount: 200,
            itemBuilder: (context, index) => index == 1
                ? const _KeptAlive()
                : SizedBox(height: 50, child: Text('$index')),
          ),
        ),
      );
      controller.jumpTo(3000);
      await tester.pump();

      expect(find.byType(_KeptAlive, skipOffstage: false), findsOneWidget);
      expect(find.text('2', skipOffstage: false), findsNothing);
    });
  });

  testWidgets('each item has its own index for screen readers', (tester) async {
    final handle = tester.ensureSemantics();
    final controller = ScrollController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      app(
        AlignedGridView.count(
          controller: controller,
          crossAxisCount: 2,
          mainAxisSpacing: 10,
          itemCount: 6,
          itemBuilder: item,
        ),
      ),
    );

    for (int i = 0; i < 4; i++) {
      expect(tester.getSemantics(find.text('$i')).indexInParent, i);
    }

    // The first row is no longer visible.
    controller.jumpTo(60);
    await tester.pump();
    SemanticsNode? node = tester.getSemantics(find.text('2'));
    while (node != null && node.scrollChildCount == null) {
      node = node.parent;
    }
    expect(node?.scrollIndex, 2);
    expect(node?.scrollChildCount, 6);
    handle.dispose();
  });

  group('main axis spacing', () {
    for (final itemCount in [6, null]) {
      testWidgets('is only between the rows, itemCount: $itemCount',
          (tester) async {
        final controller = ScrollController();
        addTearDown(controller.dispose);
        await tester.pumpWidget(
          app(
            AlignedGridView.count(
              controller: controller,
              crossAxisCount: 2,
              mainAxisSpacing: 10,
              itemCount: itemCount,
              itemBuilder: item,
            ),
          ),
        );

        expect(tester.getRect(find.text('0')).top, 0);
        expect(tester.getRect(find.text('2')).top, 60);

        controller.jumpTo(70);
        await tester.pumpAndSettle();

        // 3 rows of 50 and 2 spacings of 10, in a viewport of 100.
        expect(controller.position.maxScrollExtent, 70);
        expect(tester.getRect(find.text('4')).bottom, 100);
      });
    }

    for (final (axisDirection, first, second) in const [
      (AxisDirection.down, Offset.zero, Offset(0, 60)),
      (AxisDirection.up, Offset(0, 150), Offset(0, 90)),
      (AxisDirection.right, Offset.zero, Offset(60, 0)),
      (AxisDirection.left, Offset(150, 0), Offset(90, 0)),
    ]) {
      testWidgets('is on the right side, $axisDirection', (tester) async {
        await tester.pumpWidget(
          app(
            width: 200,
            height: 200,
            AlignedGridView.count(
              scrollDirection: axisDirectionToAxis(axisDirection),
              reverse: axisDirectionIsReversed(axisDirection),
              crossAxisCount: 1,
              mainAxisSpacing: 10,
              itemCount: 2,
              itemBuilder: (context, index) =>
                  SizedBox(key: ValueKey(index), width: 50, height: 50),
            ),
          ),
        );

        expect(tester.getTopLeft(find.byKey(const ValueKey(0))), first);
        expect(tester.getTopLeft(find.byKey(const ValueKey(1))), second);
      });
    }

    testWidgets('is on the right side before the center of the viewport',
        (tester) async {
      const center = ValueKey('center');
      await tester.pumpWidget(
        app(
          height: 200,
          CustomScrollView(
            center: center,
            anchor: 1,
            slivers: [
              SliverAlignedGrid.count(
                crossAxisCount: 1,
                mainAxisSpacing: 10,
                itemCount: 2,
                itemBuilder: item,
              ),
              const SliverToBoxAdapter(key: center, child: SizedBox()),
            ],
          ),
        ),
      );

      expect(tester.getRect(find.text('0')).bottom, 200);
      expect(tester.getRect(find.text('1')).bottom, 140);
    });

    testWidgets('does not need a Scrollable', (tester) async {
      await tester.pumpWidget(
        app(
          Viewport(
            offset: ViewportOffset.zero(),
            slivers: [
              SliverAlignedGrid.count(
                crossAxisCount: 2,
                mainAxisSpacing: 10,
                itemCount: 6,
                itemBuilder: item,
              ),
            ],
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(tester.getRect(find.text('2')).top, 60);
    });
  });

  testWidgets('the state of a keyed item follows it in its row',
      (tester) async {
    Widget build(List<int> ids) => app(
          AlignedGridView.count(
            crossAxisCount: 2,
            itemCount: ids.length,
            itemBuilder: (context, index) =>
                _Stateful(ids[index], key: ValueKey(ids[index])),
          ),
        );
    await tester.pumpWidget(build([1, 2]));
    final state = tester.state(find.byKey(const ValueKey(1)));

    await tester.pumpWidget(build([2, 1]));

    expect(tester.state(find.byKey(const ValueKey(1))), same(state));
  });
}

class _Stateful extends StatefulWidget {
  const _Stateful(this.id, {super.key});

  final int id;

  @override
  State<_Stateful> createState() => _StatefulState();
}

class _StatefulState extends State<_Stateful> {
  @override
  Widget build(BuildContext context) =>
      SizedBox(height: 50, child: Text('${widget.id}'));
}

class _KeptAlive extends StatefulWidget {
  const _KeptAlive();

  @override
  State<_KeptAlive> createState() => _KeptAliveState();
}

class _KeptAliveState extends State<_KeptAlive>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return const SizedBox(height: 50);
  }
}
