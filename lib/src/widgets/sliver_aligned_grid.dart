import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_staggered_grid_view/src/rendering/sliver_simple_grid_delegate.dart';
import 'package:flutter_staggered_grid_view/src/widgets/uniform_track.dart';

/// A sliver that places multiple box children in a two dimensional arrangement.
///
/// [SliverAlignedGrid] places its children in a grid where each track has the
/// main axis extent of the widest child. Each child is stretched to match the
/// track main axis extent.
class SliverAlignedGrid extends StatelessWidget {
  /// Creates a custom [SliverAlignedGrid].
  const SliverAlignedGrid({
    Key? key,
    required this.itemBuilder,
    this.itemCount,
    required this.gridDelegate,
    this.mainAxisSpacing = 0,
    this.crossAxisSpacing = 0,
    this.addAutomaticKeepAlives = true,
    this.addRepaintBoundaries = true,
  }) : super(key: key);

  /// Creates a sliver that places multiple box children in an aligned
  /// arrangement with a fixed number of tiles in the cross axis.
  ///
  /// The [crossAxisCount], [mainAxisSpacing] and [crossAxisSpacing] arguments
  /// must be greater than zero.
  SliverAlignedGrid.count({
    Key? key,
    required NullableIndexedWidgetBuilder itemBuilder,
    int? itemCount,
    required int crossAxisCount,
    double mainAxisSpacing = 0,
    double crossAxisSpacing = 0,
    bool addAutomaticKeepAlives = true,
    bool addRepaintBoundaries = true,
  }) : this(
          key: key,
          itemBuilder: itemBuilder,
          itemCount: itemCount,
          gridDelegate: SliverSimpleGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
          ),
          mainAxisSpacing: mainAxisSpacing,
          crossAxisSpacing: crossAxisSpacing,
          addAutomaticKeepAlives: addAutomaticKeepAlives,
          addRepaintBoundaries: addRepaintBoundaries,
        );

  /// Creates a sliver that places multiple box children in an aligned
  /// arrangement with tiles that each have a maximum cross-axis extent.
  ///
  /// The [maxCrossAxisExtent], [mainAxisSpacing] and [crossAxisSpacing]
  /// arguments must be greater than zero.
  SliverAlignedGrid.extent({
    Key? key,
    required NullableIndexedWidgetBuilder itemBuilder,
    int? itemCount,
    required double maxCrossAxisExtent,
    double mainAxisSpacing = 0,
    double crossAxisSpacing = 0,
    bool addAutomaticKeepAlives = true,
    bool addRepaintBoundaries = true,
  }) : this(
          key: key,
          itemBuilder: itemBuilder,
          itemCount: itemCount,
          gridDelegate: SliverSimpleGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: maxCrossAxisExtent,
          ),
          mainAxisSpacing: mainAxisSpacing,
          crossAxisSpacing: crossAxisSpacing,
          addAutomaticKeepAlives: addAutomaticKeepAlives,
          addRepaintBoundaries: addRepaintBoundaries,
        );

  /// {@macro fsgv.global.mainAxisSpacing}
  final double mainAxisSpacing;

  /// {@macro fsgv.global.crossAxisSpacing}
  final double crossAxisSpacing;

  /// {@macro fsgv.global.gridDelegate}
  final SliverSimpleGridDelegate gridDelegate;

  /// Called to build children for the sliver.
  ///
  /// Will be called only for indices greater than or equal to zero and less
  /// than [itemCount] (if [itemCount] is non-null).
  ///
  /// Should return null if asked to build a widget with a greater index than
  /// exists.
  ///
  /// The rows of children returned by this builder are wrapped in
  /// [RepaintBoundary] widgets if [addRepaintBoundaries] is true.
  final NullableIndexedWidgetBuilder itemBuilder;

  /// The total number of children this delegate can provide.
  ///
  /// If null, the number of children is determined by the least index for which
  /// [itemBuilder] returns null.
  final int? itemCount;

  /// Whether to wrap each row of children in an [AutomaticKeepAlive].
  ///
  /// Typically, children in lazy list are wrapped in [AutomaticKeepAlive]
  /// widgets so that children can use [KeepAliveNotification]s to preserve
  /// their state when they would otherwise be garbage collected off-screen.
  ///
  /// This feature (and [addRepaintBoundaries]) must be disabled if the children
  /// are going to manually maintain their [KeepAlive] state. It may also be
  /// more efficient to disable this feature if it is known ahead of time that
  /// none of the children will ever try to keep themselves alive.
  ///
  /// Defaults to true.
  final bool addAutomaticKeepAlives;

  /// Whether to wrap each row of children in a [RepaintBoundary].
  ///
  /// Typically, children in a scrolling container are wrapped in repaint
  /// boundaries so that they do not need to be repainted as the list scrolls.
  /// If the children are easy to repaint (e.g., solid color blocks or a short
  /// snippet of text), it might be more efficient to not add a repaint boundary
  /// and simply repaint the children during scrolling.
  ///
  /// Defaults to true.
  final bool addRepaintBoundaries;

  @override
  Widget build(BuildContext context) {
    final localItemCount = itemCount;

    // The builder of SliverLayoutBuilder is called every time the scroll
    // offset changes. We return the same list while the layout of the tracks
    // does not change, otherwise every visible child would be rebuilt.
    Widget? list;
    int? listCrossAxisCount;
    AxisDirection? listCrossAxisDirection;
    AxisDirection? listMainAxisDirection;

    return SliverLayoutBuilder(
      builder: (context, constraints) {
        final crossAxisCount = gridDelegate.getCrossAxisCount(
          constraints,
          crossAxisSpacing,
        );
        // The direction in which the rows are placed, which is reversed when the
        // sliver is before the center of the viewport.
        final mainAxisDirection = applyGrowthDirectionToAxisDirection(
          constraints.axisDirection,
          constraints.growthDirection,
        );
        final previousList = list;
        if (previousList != null &&
            listCrossAxisCount == crossAxisCount &&
            listCrossAxisDirection == constraints.crossAxisDirection &&
            listMainAxisDirection == mainAxisDirection) {
          return previousList;
        }
        listCrossAxisCount = crossAxisCount;
        listCrossAxisDirection = constraints.crossAxisDirection;
        listMainAxisDirection = mainAxisDirection;

        final listItemCount = localItemCount == null
            ? null
            : (localItemCount + crossAxisCount - 1) ~/ crossAxisCount;
        // The spacing is a part of the row which follows it, so that there is
        // none after the last row, even when the number of items is unknown.
        final spacing = switch (mainAxisDirection) {
          AxisDirection.down => EdgeInsets.only(top: mainAxisSpacing),
          AxisDirection.up => EdgeInsets.only(bottom: mainAxisSpacing),
          AxisDirection.right => EdgeInsets.only(left: mainAxisSpacing),
          AxisDirection.left => EdgeInsets.only(right: mainAxisSpacing),
        };
        return list = SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, index) {
              final startIndex = index * crossAxisCount;
              final children = [
                for (int i = 0; i < crossAxisCount; i++)
                  _buildItem(context, startIndex + i, itemCount),
              ].whereType<Widget>();

              if (children.isEmpty) {
                return null;
              }

              return Padding(
                padding: index == 0 ? EdgeInsets.zero : spacing,
                child: UniformTrack(
                  direction: constraints.crossAxisDirection,
                  division: crossAxisCount,
                  spacing: crossAxisSpacing,
                  children: [...children],
                ),
              );
            },
            childCount: listItemCount,
            addAutomaticKeepAlives: addAutomaticKeepAlives,
            addRepaintBoundaries: addRepaintBoundaries,
            // The indexes are those of the items, not those of the rows.
            addSemanticIndexes: false,
          ),
        );
      },
    );
  }

  Widget? _buildItem(BuildContext context, int index, int? childCount) {
    if (index < 0 || (childCount != null && index >= childCount)) {
      return null;
    }

    final child = itemBuilder(context, index);
    if (child == null) {
      return null;
    }

    final key = child.key;
    return IndexedSemantics(
      // The state of an item with a key follows it in its row. The key is
      // wrapped because a GlobalKey can't be used twice.
      key: key == null ? null : ValueKey<Key>(key),
      index: index,
      child: child,
    );
  }
}
