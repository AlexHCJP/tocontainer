import 'package:flutter/widgets.dart';

const _red = Color(0xFFFF0000);
const _blue = Color(0x880000FF);
const _pad = EdgeInsets.fromLTRB(1, 2, 3, 4);

/// Nested widgets, and some that are left alone. [x] is a small child.
List<Widget> samples(Widget x) => [
  x,
  SizedBox(width: 50, child: x),
  SizedBox(height: 50, child: x),
  SizedBox(width: 50, height: 40),
  Container(width: 50, height: 40, color: _red),
  SizedBox(width: double.infinity, child: x),
  ConstrainedBox(constraints: const BoxConstraints(minWidth: 60), child: x),
  ConstrainedBox(
    constraints: const BoxConstraints(
      minWidth: 60,
      maxHeight: 70,
    ).tighten(width: 30, height: 90),
    child: x,
  ),
  ColoredBox(color: _red, child: x),
  Padding(padding: _pad, child: x),
  Padding(padding: _pad, child: x),
  Align(alignment: Alignment.bottomRight, child: x),
  Transform(transform: Matrix4.rotationZ(0.2), child: x),
  Transform(
    transform: Matrix4.rotationZ(0.2),
    alignment: Alignment.center,
    child: x,
  ),
  DecoratedBox(
    decoration: BoxDecoration(
      color: _red,
      borderRadius: BorderRadius.circular(8),
    ),
    child: x,
  ),
  DecoratedBox(
    decoration: BoxDecoration(border: Border.all(width: 3)),
    position: DecorationPosition.foreground,
    child: x,
  ),
  for (final border in [true, false])
    Container(
      decoration: BoxDecoration(border: border ? Border.all(width: 2) : null),
      padding: _pad,
      child: x,
    ),
  Container(
    decoration: BoxDecoration(color: _red, border: Border.all()),
    child: x,
  ),
  Container(
    decoration: const BoxDecoration(
      border: Border(left: BorderSide(width: 5), bottom: BorderSide()),
    ),
    alignment: Alignment.topLeft,
    child: x,
  ),
  Container(
    decoration: const BoxDecoration(
      border: Border.symmetric(vertical: BorderSide(width: 4)),
    ),
    child: x,
  ),
  Container(
    width: 50,
    height: 40,
    decoration: BoxDecoration(border: Border.all(width: 3)),
  ),
  Container(
    transform: Matrix4.translationValues(5, 6, 0),
    margin: _pad,
    width: 80,
    height: 70,
    foregroundDecoration: const BoxDecoration(color: _blue),
    decoration: const BoxDecoration(color: _red),
    padding: _pad,
    alignment: Alignment.topRight,
    child: Container(color: _blue, padding: _pad, child: x),
  ),
];
