import 'package:uncontainer/rewriting.dart';

import 'to_container.dart';

/// Runs the `tocontainer` command and returns its exit code.
Future<int> run(List<String> arguments, StringSink out) => const RewriteCommand(
  name: 'tocontainer',
  description: 'Collects nested widgets into one Container.',
  rewrite: toContainer,
).run(arguments, out);
