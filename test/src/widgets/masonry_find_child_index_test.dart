import 'package:flutter/widgets.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget buildItem(int id) => _Item(key: ValueKey(id), id: id);

  int? findIndex(List<int> ids, Key key) {
    final index = ids.indexOf((key as ValueKey<int>).value);
    return index < 0 ? null : index;
  }

  const delegate = SliverSimpleGridDelegateWithFixedCrossAxisCount(
    crossAxisCount: 2,
  );
  final builders = <String, Widget Function(List<int> ids)>{
    'MasonryGridView.builder': (ids) => MasonryGridView.builder(
          gridDelegate: delegate,
          itemCount: ids.length,
          findChildIndexCallback: (key) => findIndex(ids, key),
          itemBuilder: (context, index) => buildItem(ids[index]),
        ),
    'MasonryGridView.count': (ids) => MasonryGridView.count(
          crossAxisCount: 2,
          itemCount: ids.length,
          findChildIndexCallback: (key) => findIndex(ids, key),
          itemBuilder: (context, index) => buildItem(ids[index]),
        ),
    'MasonryGridView.extent': (ids) => MasonryGridView.extent(
          maxCrossAxisExtent: 400,
          itemCount: ids.length,
          findChildIndexCallback: (key) => findIndex(ids, key),
          itemBuilder: (context, index) => buildItem(ids[index]),
        ),
    'SliverMasonryGrid.count': (ids) => CustomScrollView(
          slivers: [
            SliverMasonryGrid.count(
              crossAxisCount: 2,
              childCount: ids.length,
              findChildIndexCallback: (key) => findIndex(ids, key),
              itemBuilder: (context, index) => buildItem(ids[index]),
            ),
          ],
        ),
    'SliverMasonryGrid.extent': (ids) => CustomScrollView(
          slivers: [
            SliverMasonryGrid.extent(
              maxCrossAxisExtent: 400,
              childCount: ids.length,
              findChildIndexCallback: (key) => findIndex(ids, key),
              itemBuilder: (context, index) => buildItem(ids[index]),
            ),
          ],
        ),
  };

  for (final MapEntry(key: name, value: build) in builders.entries) {
    testWidgets('$name keeps the state of the items with a callback',
        (tester) async {
      Future<void> pump(List<int> ids) => tester.pumpWidget(
            Directionality(
              textDirection: TextDirection.ltr,
              child: build(ids),
            ),
          );
      State stateOf(int id) => tester.state(find.byKey(ValueKey(id)));

      await pump([1, 2, 3, 4]);
      final states = {
        for (final id in [1, 2, 3, 4]) id: stateOf(id),
      };

      await pump([0, 1, 2, 3, 4]);
      for (final id in [1, 2, 3, 4]) {
        expect(stateOf(id), same(states[id]));
      }

      await pump([0, 4, 2, 1]);
      for (final id in [1, 2, 4]) {
        expect(stateOf(id), same(states[id]));
      }
      expect(find.byKey(const ValueKey(3)), findsNothing);
    });
  }
}

class _Item extends StatefulWidget {
  const _Item({super.key, required this.id});

  final int id;

  @override
  State<_Item> createState() => _ItemState();
}

class _ItemState extends State<_Item> {
  @override
  Widget build(BuildContext context) => SizedBox(height: 50.0 + widget.id * 10);
}
