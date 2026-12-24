# flutter_staggered_grid_view

![Masonry, quilted and staired grids scrolling side by side][banner]

[![Pub version](https://img.shields.io/pub/v/flutter_staggered_grid_view?color=2A9D8F)][pub] [![Likes](https://img.shields.io/pub/likes/flutter_staggered_grid_view?color=2A9D8F)][pub] [![Downloads](https://img.shields.io/pub/dm/flutter_staggered_grid_view?color=2A9D8F)][pub] [![Sponsor](https://img.shields.io/badge/sponsor-%E2%9D%A4-E76F51)][sponsor]

**Six grid layouts for Flutter**, from Pinterest-like masonry to magazine-style patterns.

## Pick your layout

| [Masonry](#masonry) | [Quilted](#quilted) | [Aligned](#aligned) |
| :---: | :---: | :---: |
| ![Masonry][masonry_preview] | ![Quilted][quilted_preview] | ![Aligned][aligned_preview] |
| Items of different heights, packed in columns. *Photos, notes, products.* | A repeated pattern of big and small tiles. *Galleries, highlights.* | Rows as high as their tallest item. *Cards with text.* |
| **[Staggered](#staggered)** | **[Woven](#woven)** | **[Staired](#staired)** |
| ![Staggered][staggered_preview] | ![Woven][woven_preview] | ![Staired][staired_preview] |
| You choose the size of each tile. *Dashboards.* | Alternating ratios, for a regular rhythm. *Product lists.* | Tiles shifted like stairs. *Editorial pages.* |

All of them but `StaggeredGrid` build their items lazily, and have a sliver version:

| Layout | Widget | Sliver |
| --- | --- | --- |
| Masonry | `MasonryGridView` | `SliverMasonryGrid` |
| Aligned | `AlignedGridView` | `SliverAlignedGrid` |
| Quilted | `GridView` + `SliverQuiltedGridDelegate` | `SliverGrid` + same delegate |
| Woven | `GridView` + `SliverWovenGridDelegate` | `SliverGrid` + same delegate |
| Staired | `GridView` + `SliverStairedGridDelegate` | `SliverGrid` + same delegate |
| Staggered | `StaggeredGrid` | none |

## Installation

```shell
flutter pub add flutter_staggered_grid_view
```

## Quick start

```dart
MasonryGridView.count(
  crossAxisCount: 2,
  mainAxisSpacing: 8,
  crossAxisSpacing: 8,
  itemCount: photos.length,
  itemBuilder: (context, index) => Image.network(photos[index].url),
)
```

In the examples below, `Tile` stands for your own widget. The [example app][example] shows each layout in action.

## Masonry

<img src="https://raw.githubusercontent.com/letsar/flutter_staggered_grid_view/assets/example_masonry.png" width="260" alt="Masonry example" />

Each item has its natural height, and goes to the column that is the least filled.

```dart
MasonryGridView.count(
  crossAxisCount: 4,
  mainAxisSpacing: 4,
  crossAxisSpacing: 4,
  itemBuilder: (context, index) => Tile(
    index: index,
    extent: (index % 5 + 1) * 100,
  ),
)
```

### Faster, when you know the size of the items

The position of an item depends on all the previous ones, so by default the grid builds each of them once. If you already know their size, for example from an API, provide a `mainAxisExtentBuilder`. Jumping far or changing the number of columns then only builds the visible items, and the scroll extent is exact from the start.

```dart
MasonryGridView.count(
  crossAxisCount: 3,
  itemCount: photos.length,
  // crossAxisExtent is the width of a column.
  mainAxisExtentBuilder: (index, crossAxisExtent) =>
      crossAxisExtent / photos[index].aspectRatio,
  itemBuilder: (context, index) => Image.network(photos[index].url),
)
```

Each item is forced to have the returned extent. Without an `itemCount`, return `null` after the last item.

### Full-width items

Use `isFullSpan` for a banner or a section header. It starts below all the columns, which are aligned again after it, so some space can be left empty above it.

```dart
MasonryGridView.count(
  crossAxisCount: 2,
  mainAxisSpacing: 4,
  crossAxisSpacing: 4,
  itemCount: 100,
  // A banner every 10 items.
  isFullSpan: (index) => index % 10 == 9,
  itemBuilder: (context, index) => Tile(
    index: index,
    extent: index % 10 == 9 ? 80 : (index % 5 + 1) * 100,
  ),
)
```

### Items which move

When an item is inserted or moved, provide a `findChildIndexCallback` so that the other ones keep their state.

```dart
MasonryGridView.count(
  crossAxisCount: 2,
  itemCount: photos.length,
  findChildIndexCallback: (key) {
    final id = (key as ValueKey<String>).value;
    final index = photos.indexWhere((photo) => photo.id == id);
    return index < 0 ? null : index;
  },
  itemBuilder: (context, index) => PhotoCard(
    key: ValueKey(photos[index].id),
    photo: photos[index],
  ),
)
```

### With other slivers

```dart
CustomScrollView(
  slivers: [
    const SliverAppBar(title: Text('Masonry')),
    SliverMasonryGrid.count(
      crossAxisCount: 4,
      mainAxisSpacing: 4,
      crossAxisSpacing: 4,
      childCount: 100,
      itemBuilder: (context, index) => Tile(
        index: index,
        extent: (index % 5 + 1) * 100,
      ),
    ),
  ],
)
```

## Quilted

<img src="https://raw.githubusercontent.com/letsar/flutter_staggered_grid_view/assets/example_quilted.png" width="260" alt="Quilted example" />

You describe a pattern of tiles, in number of rows and columns, and it is repeated. The cells are square. It is a delegate for the `GridView` and `SliverGrid` of Flutter.

```dart
GridView.custom(
  gridDelegate: SliverQuiltedGridDelegate(
    crossAxisCount: 4,
    mainAxisSpacing: 4,
    crossAxisSpacing: 4,
    repeatPattern: QuiltedGridRepeatPattern.inverted,
    pattern: const [
      QuiltedGridTile(2, 2),
      QuiltedGridTile(1, 1),
      QuiltedGridTile(1, 1),
      QuiltedGridTile(1, 2),
    ],
  ),
  childrenDelegate: SliverChildBuilderDelegate(
    (context, index) => Tile(index: index),
  ),
)
```

## Aligned

<img src="https://raw.githubusercontent.com/letsar/flutter_staggered_grid_view/assets/example_aligned.png" width="260" alt="Aligned example" />

All the items of a row have the height of the tallest one, like in a CSS grid.

```dart
AlignedGridView.count(
  crossAxisCount: 4,
  mainAxisSpacing: 4,
  crossAxisSpacing: 4,
  itemBuilder: (context, index) => Tile(
    index: index,
    extent: (index % 7 + 1) * 30,
  ),
)
```

In a `CustomScrollView`, use `SliverAlignedGrid.count` with the same parameters.

## Staggered

<img src="https://raw.githubusercontent.com/letsar/flutter_staggered_grid_view/assets/example_staggered.png" width="260" alt="Staggered example" />

You choose how many cells each tile takes. All the tiles are built at once and the grid does not scroll by itself, so keep it for a small number of items.

```dart
StaggeredGrid.count(
  crossAxisCount: 4,
  mainAxisSpacing: 4,
  crossAxisSpacing: 4,
  children: const [
    StaggeredGridTile.count(
      crossAxisCellCount: 2,
      mainAxisCellCount: 2,
      child: Tile(index: 0),
    ),
    StaggeredGridTile.count(
      crossAxisCellCount: 2,
      mainAxisCellCount: 1,
      child: Tile(index: 1),
    ),
    StaggeredGridTile.count(
      crossAxisCellCount: 1,
      mainAxisCellCount: 1,
      child: Tile(index: 2),
    ),
    StaggeredGridTile.count(
      crossAxisCellCount: 1,
      mainAxisCellCount: 1,
      child: Tile(index: 3),
    ),
    StaggeredGridTile.count(
      crossAxisCellCount: 4,
      mainAxisCellCount: 2,
      child: Tile(index: 4),
    ),
  ],
)
```

| Constructor | Height of the tile |
| --- | --- |
| `StaggeredGridTile.count` | A number of cells, which can be fractional. The cells are square. |
| `StaggeredGridTile.extent` | A fixed number of pixels. |
| `StaggeredGridTile.fit` | The height of its content. Use it with an `AspectRatio` for other ratios. |

By default, a tile can fill a hole left before a previous one. To keep the tiles in reading order, set `placement: StaggeredGridPlacement.sparse`.

## Woven

<img src="https://raw.githubusercontent.com/letsar/flutter_staggered_grid_view/assets/example_woven.png" width="260" alt="Woven example" />

Each tile of the pattern has an aspect ratio, and can be narrower than its column with `crossAxisRatio`. The rows are as high as their tallest tile.

```dart
GridView.custom(
  gridDelegate: SliverWovenGridDelegate.count(
    crossAxisCount: 2,
    mainAxisSpacing: 8,
    crossAxisSpacing: 8,
    pattern: const [
      WovenGridTile(1),
      WovenGridTile(
        5 / 7,
        crossAxisRatio: 0.9,
        alignment: AlignmentDirectional.centerEnd,
      ),
    ],
  ),
  childrenDelegate: SliverChildBuilderDelegate(
    (context, index) => Tile(index: index),
  ),
)
```

## Staired

<img src="https://raw.githubusercontent.com/letsar/flutter_staggered_grid_view/assets/example_staired.png" width="260" alt="Staired example" />

Each tile has a share of the available width and an aspect ratio, and is shifted from the previous one. The rows go back and forth, unless you set `alternateDirections: false`.

```dart
GridView.custom(
  gridDelegate: SliverStairedGridDelegate(
    crossAxisSpacing: 48,
    mainAxisSpacing: 24,
    startCrossAxisDirectionReversed: true,
    pattern: const [
      StairedGridTile(0.5, 1),
      StairedGridTile(0.5, 3 / 4),
      StairedGridTile(1.0, 10 / 4),
    ],
  ),
  childrenDelegate: SliverChildBuilderDelegate(
    (context, index) => Tile(index: index),
  ),
)
```

See the [API reference][api] for all the parameters.

## Support this package

I'm [Romain](https://github.com/letsar), and I maintain this package in my free time. If it saves time for you or your company, you can [sponsor me on GitHub][sponsor] or [buy me a coffee][coffee]. It gives me more time to answer issues, review pull requests and keep up with new Flutter versions.

Thank you to [Tommy](https://github.com/Tom3652), the first sponsor of this package, who made its big rewrite and performance work possible.

[<img src="https://avatars.githubusercontent.com/u/32631467?v=4" width="64" alt="Tom3652" />](https://github.com/Tom3652)

You may also like my other packages: [flutter_slidable](https://pub.dev/packages/flutter_slidable) (swipe actions for list items), [flutter_sticky_header](https://pub.dev/packages/flutter_sticky_header) (sticky headers for slivers), [gap](https://pub.dev/packages/gap) (space between widgets), [overflow_view](https://pub.dev/packages/overflow_view) (show what fits, count the rest).

## Contributing

Found a bug or missing a feature? [Open an issue][issues]. [Pull requests][pulls] are welcome too. The [changelog][changelog] lists what is new in each version.

<!-- Links -->
[banner]: https://raw.githubusercontent.com/letsar/flutter_staggered_grid_view/assets/banner.gif
[pub]: https://pub.dev/packages/flutter_staggered_grid_view
[api]: https://pub.dev/documentation/flutter_staggered_grid_view/latest/
[example]: https://github.com/letsar/flutter_staggered_grid_view/tree/master/example
[changelog]: https://github.com/letsar/flutter_staggered_grid_view/blob/master/CHANGELOG.md
[issues]: https://github.com/letsar/flutter_staggered_grid_view/issues
[pulls]: https://github.com/letsar/flutter_staggered_grid_view/pulls
[sponsor]: https://github.com/sponsors/letsar
[coffee]: https://www.buymeacoffee.com/romainrastel
[staggered_preview]: https://raw.githubusercontent.com/letsar/flutter_staggered_grid_view/master/docs/images/staggered.png
[masonry_preview]: https://raw.githubusercontent.com/letsar/flutter_staggered_grid_view/master/docs/images/masonry.png
[quilted_preview]: https://raw.githubusercontent.com/letsar/flutter_staggered_grid_view/master/docs/images/quilted.png
[woven_preview]: https://raw.githubusercontent.com/letsar/flutter_staggered_grid_view/master/docs/images/woven.png
[staired_preview]: https://raw.githubusercontent.com/letsar/flutter_staggered_grid_view/master/docs/images/staired.png
[aligned_preview]: https://raw.githubusercontent.com/letsar/flutter_staggered_grid_view/master/docs/images/aligned.png
