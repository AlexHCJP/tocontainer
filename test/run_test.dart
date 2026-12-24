import 'dart:io';

import 'package:test/test.dart';
import 'package:tocontainer/src/run.dart';

import 'support.dart';

void main() {
  const before =
      "import 'package:flutter/widgets.dart';\n\n"
      'Widget f(Widget x) =>\n'
      '    SizedBox(width: 1, child: Align(child: x, alignment: .center));\n';

  test('dry run reports and writes nothing', () async {
    final dir = project({'lib/a.dart': before});
    final out = StringBuffer();
    expect(await run([dir.path], out), 0);
    expect(File('${dir.path}/lib/a.dart').readAsStringSync(), before);
    expect('$out', contains('Container (from SizedBox > Align)'));
  });

  test('--apply writes formatted code', () async {
    final dir = project({'lib/a.dart': before});
    expect(await run(['--apply', dir.path], StringBuffer()), 0);
    expect(
      File('${dir.path}/lib/a.dart').readAsStringSync(),
      "import 'package:flutter/widgets.dart';\n\n"
      'Widget f(Widget x) => '
      'Container(width: 1, alignment: .center, child: x);\n',
    );
  });

  test('--help names this command', () async {
    final out = StringBuffer();
    expect(await run(['--help'], out), 0);
    expect('$out', contains('Usage: tocontainer'));
  });
}
