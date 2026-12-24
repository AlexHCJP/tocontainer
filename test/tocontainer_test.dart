import 'package:analyzer/dart/analysis/analysis_context_collection.dart';
import 'package:analyzer/dart/analysis/results.dart';
import 'package:test/test.dart';
import 'package:tocontainer/tocontainer.dart';

import 'support.dart';

const _header = '''
import 'package:flutter/widgets.dart';
import 'package:flutter/widgets.dart' as w;
late Widget x; late Widget? maybe; late Key k; late Color c; late Color? maybeColor;
late EdgeInsets p; late EdgeInsets m; late BoxConstraints b; late bool flag;
late Decoration d; late Matrix4 t; late AlignmentGeometry a; late double? size; late Clip clip; late double n; late Border border; double call() => 1;
class S { static const none = Clip.hardEdge; }
''';

typedef Result = ({String expression, List<Finding> findings});

/// Every case is a file of one shared package: starting the analyzer is the
/// slow part, so it happens once.
final _cases = <String>[];
late final String _root;
late final AnalysisContextCollection _contexts;

/// Registers [expression] and returns a function that converts it.
Future<Result> Function() convert(
  String expression, {
  String header = _header,
}) {
  final prefix = '$header\nObject? f() => ';
  final path = 'lib/case${_cases.length}.dart';
  _cases.add('$prefix$expression;');
  return () async {
    final file = '$_root/$path';
    final unit =
        await _contexts.contextFor(file).currentSession.getResolvedUnit(file)
            as ResolvedUnitResult;
    final result = toContainer(unit);
    return (
      expression: result.source.substring(
        prefix.length,
        result.source.length - 1,
      ),
      findings: result.findings,
    );
  };
}

/// Layout of the code is `dart format`'s job, so whitespace does not count.
String squash(String s) =>
    s.replaceAll(RegExp(r'\s'), '').replaceAll(',)', ')');

void collects(String before, String after) {
  final result = convert(before);
  test('collects $before', () async {
    expect(squash((await result()).expression), squash(after));
  });
}

void keeps(String before) => collects(before, before);

void main() {
  late final void Function() dispose;
  setUpAll(() {
    final (dir, disposeProject) = createProject({
      for (final (i, text) in _cases.indexed) 'lib/case$i.dart': text,
    });
    dispose = disposeProject;
    _root = dir.path;
    _contexts = AnalysisContextCollection(includedPaths: [_root]);
  });
  tearDownAll(() async {
    await _contexts.dispose();
    dispose();
  });

  collects(
    'Padding(padding: m, child: ColoredBox(color: c, child: x))',
    'Container(margin: m, color: c, child: x)',
  );
  collects(
    'ColoredBox(color: c, child: Padding(padding: p, child: x))',
    'Container(color: c, padding: p, child: x)',
  );
  collects(
    'Padding(padding: m, child: Padding(padding: p, child: x))',
    'Container(margin: m, padding: p, child: x)',
  );
  collects(
    'SizedBox(width: 1, height: 2, child: ColoredBox(color: c))',
    'Container(width: 1, height: 2, color: c)',
  );
  collects(
    'Transform(key: k, transform: t, alignment: a, child: Padding(padding: m, child: ConstrainedBox(constraints: b, child: SizedBox(width: 1, child: DecoratedBox(decoration: d, position: DecorationPosition.foreground, child: DecoratedBox(decoration: BoxDecoration(), child: Padding(padding: p, child: Align(alignment: a, child: x))))))))',
    'Container(key: k, transform: t, transformAlignment: a, margin: m, constraints: b, width: 1, foregroundDecoration: d, decoration: BoxDecoration(), padding: p, alignment: a, child: x)',
  );
  collects(
    'w.SizedBox(width: 1, child: w.Align(alignment: a, child: x))',
    'w.Container(width: 1, alignment: a, child: x)',
  );
  // The rest of a chain that does not fit starts a new one.
  collects(
    'Align(alignment: a, child: SizedBox(width: 1, child: ColoredBox(color: c, child: x)))',
    'Align(alignment: a, child: Container(width: 1, color: c, child: x))',
  );
  collects(
    'Padding(padding: m, child: SizedBox(width: 1, child: Column(children: [Padding(padding: p, child: Align(alignment: a, child: x))])))',
    'Container(margin: m, width: 1, child: Column(children: [Container(padding: p, alignment: a, child: x)]))',
  );

  // Container adds the border width itself.
  collects(
    'DecoratedBox(decoration: BoxDecoration(border: Border.all(width: 2)), child: Padding(padding: p.add(const EdgeInsets.all(2)), child: x))',
    'Container(decoration: BoxDecoration(border: Border.all(width: 2)), padding: p, child: x)',
  );
  collects(
    'DecoratedBox(decoration: BoxDecoration(border: Border.all()), child: Padding(padding: const EdgeInsets.all(1), child: x))',
    'Container(decoration: BoxDecoration(border: Border.all()), child: x)',
  );
  keeps(
    'DecoratedBox(decoration: BoxDecoration(border: Border.all()), child: Padding(padding: p, child: x))',
  );
  keeps('DecoratedBox(decoration: d, child: Padding(padding: p, child: x))');

  keeps('Padding(padding: p, child: x)');
  keeps('SizedBox(width: 1, height: 1)');
  keeps(
    'Padding(padding: p, child: const SizedBox(width: 1, child: Text("")))',
  );
  keeps(
    'DecoratedBox(decoration: BoxDecoration(), child: ColoredBox(color: c, child: x))',
  );
  keeps('Padding(padding: p, child: ColoredBox(key: k, color: c, child: x))');
  keeps('Padding(padding: p, child: ColoredBox(color: c, child: maybe))');
  keeps('SizedBox(width: 1, child: ColoredBox(color: c))');
  keeps('Padding(padding: p, child: w.ColoredBox(color: c, child: x))');
  keeps(
    'Transform(transform: t, transformHitTests: false, child: Padding(padding: p, child: x))',
  );
  keeps('Padding(padding: p, /* why */ child: ColoredBox(color: c, child: x))');
}
