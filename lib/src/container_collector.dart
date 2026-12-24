import 'package:analyzer/dart/ast/ast.dart';
import 'package:uncontainer/rewriting.dart';

import 'widget_chain.dart';

/// Finds nested widgets and writes one `Container` for them.
class ContainerCollector extends SourceRewriter {
  ContainerCollector(super.file);

  @override
  Set<String> get widgets => {for (final layer in Layer.values) layer.widget};

  @override
  void visitInstanceCreationExpression(InstanceCreationExpression node) {
    final chain = WidgetChain.startingAt(node, file);
    if (chain == null) return super.visitInstanceCreationExpression(node);
    if (_whyNot(chain) case final reason?) {
      report(Finding.skipped(file.lineOf(node), reason));
      return super.visitInstanceCreationExpression(node);
    }
    report(Finding.collected(file.lineOf(node), chain.widgets));
    replace(node, _container(chain));
  }

  String? _whyNot(WidgetChain chain) {
    if (file.hasErrorIn(chain.node)) return 'there is an error inside';
    final prefix = chain.node.constructorName.type.importPrefix;
    if (!file.seesFlutter('Container', prefix: prefix)) {
      return 'Container does not mean the Flutter one here, check the imports';
    }
    final kept = [?chain.key, ...chain.arguments.values, ?chain.child];
    return file.hasCommentOutside(kept, within: chain.node)
        ? 'a comment would be lost'
        : null;
  }

  String _container(WidgetChain chain) {
    final arguments = {
      'key': ?chain.key,
      ...chain.arguments,
      'child': ?chain.child,
    };
    return '${chain.prefix}Container(${[for (final MapEntry(key: name, :value) in arguments.entries) '$name: ${source(value)}'].join(', ')},)';
  }
}
