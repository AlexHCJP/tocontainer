![Frame](screenshots/contributors.png)

# 📦 Tocontainer

<div align="center">
  <a href="https://pub.dev/packages/tocontainer">
    <img src="https://img.shields.io/pub/v/tocontainer?label=Pub&logo=dart" alt="Pub Package" />
  </a>
  <a href="https://pub.dev/packages/tocontainer">
    <img src="https://img.shields.io/pub/likes/tocontainer?style=flat&logo=dart&label=Likes" alt="Pub Likes" />
  </a>
  <a href="https://pub.dev/packages/tocontainer/score">
    <img src="https://img.shields.io/pub/points/tocontainer?label=Score&logo=dart" alt="Pub Score" />
  </a>
  <a href="https://pub.dev/packages/tocontainer">
    <img src="https://img.shields.io/pub/dm/tocontainer?style=flat&color=blue&logo=dart&label=Downloads" alt="Pub Monthly Downloads" />
  </a>
  <a href="https://github.com/bangertstudio-kz/tocontainer">
    <img src="https://img.shields.io/github/stars/bangertstudio-kz/tocontainer?style=flat&logo=github&colorB=deeppink&label=Stars" alt="Star on Github" />
  </a>
  <a href="https://github.com/bangertstudio-kz/tocontainer">
    <img src="https://img.shields.io/github/forks/bangertstudio-kz/tocontainer?color=orange&label=Forks&logo=github" alt="Forks on Github" />
  </a>
  <a href="https://github.com/bangertstudio-kz/tocontainer/graphs/contributors">
    <img src="https://img.shields.io/github/contributors/bangertstudio-kz/tocontainer?style=flat&logo=github&colorB=yellow&label=Contributors" alt="Contributors" />
  </a>
  <a href="https://github.com/bangertstudio-kz/tocontainer/issues">
    <img src="https://img.shields.io/github/issues/bangertstudio-kz/tocontainer?label=Issues&logo=github&color=purple" alt="Issues" />
  </a>
  <a href="https://github.com/bangertstudio-kz/tocontainer">
    <img src="https://img.shields.io/github/languages/code-size/bangertstudio-kz/tocontainer?logo=github&color=blue&label=Size" alt="Code size" />
  </a>
  <a href="https://github.com/bangertstudio-kz/tocontainer/blob/HEAD/LICENSE">
    <img src="https://img.shields.io/github/license/bangertstudio-kz/tocontainer?label=License&color=red&logo=Leanpub" alt="License" />
  </a>
  <a href="https://pub.dev/packages/tocontainer">
    <img src="https://img.shields.io/badge/Platform-macOS%20%7C%20Windows%20%7C%20Linux-blue.svg?logo=dart" alt="Platform" />
  </a>
</div>

A Dart command-line tool that collects nested Flutter widgets into one `Container`. The way back is [uncontainer](https://pub.dev/packages/uncontainer).

```dart
// before
Padding(
  padding: m,
  child: SizedBox(width: 100, child: ColoredBox(color: c, child: x)),
)

// after
Container(margin: m, width: 100, color: c, child: x)
```

## 📋 Features

- 🎯 Collects only what a `Container` equals: same layout and painting
- 🔍 Shows what would change before it touches a file
- 🛡️ Analyzes the new code in memory first; a file that would add a compile error is left alone
- 🪆 Handles chains inside chains, import prefixes and dot shorthands

## 🚀 Installation

### Globally

```shell
dart pub global activate tocontainer
```

### In a project (as dev dependency)

```shell
dart pub add -d tocontainer
```

Or manually in `pubspec.yaml`:

```yaml
dev_dependencies:
  tocontainer: ^0.1.0
```

Then run as `dart run tocontainer`.

## 📖 Usage

```shell
# show what would change in the current folder
tocontainer

# rewrite the files
tocontainer --apply

# only this path
tocontainer --apply lib
```

Run `flutter pub get` in the project first and commit your work: git is the undo. Rewritten files are formatted with `dart format`.

### Available Flags

| Flag | Description |
|------|-------------|
| `--apply` | Rewrite the files; without it nothing is written |
| `-h, --help` | Print usage information |

## 🔨 What becomes what

Two widgets or more, directly inside each other, in this order from the outside in. Any of them can be missing:

| Widget | Argument |
|---|---|
| `Transform` | `transform`, `transformAlignment` |
| `Padding` | `margin` |
| `ConstrainedBox` | `constraints` |
| `SizedBox` | `width`, `height` |
| `DecoratedBox` in the foreground | `foregroundDecoration` |
| `DecoratedBox` | `decoration` |
| `ColoredBox` | `color`, `isAntiAlias` |
| `Padding` | `padding` |
| `Align` | `alignment` |

## ⚠️ What is left alone

- A single widget: a `Container` would not make it simpler.
- `const` widgets: a `Container` cannot be `const`.
- A widget with an argument `Container` does not have, such as
  `transformHitTests`.
- A widget with a `key`, unless it is the outermost.
- `DecoratedBox` around `ColoredBox`: `Container` does not allow `color`
  together with `decoration`.
- A `DecoratedBox` with a border, unless the `Padding` inside makes room for it
  the way [uncontainer](https://pub.dev/packages/uncontainer) writes it.
- A child that may be `null`, or none, without a fixed `width` and `height`.

`*.g.dart` and `*.freezed.dart` are skipped.

## 💡 Good to know

Tests that look for a widget that was collected, such as `find.byType(Padding)`, may need a new finder. Run your tests afterwards.
