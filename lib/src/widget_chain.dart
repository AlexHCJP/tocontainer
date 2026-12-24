import 'package:analyzer/dart/ast/ast.dart';
import 'package:uncontainer/rewriting.dart';

typedef _Link = ({InstanceCreationExpression node, Layer layer});

/// Widgets directly inside each other that a single `Container` equals.
class WidgetChain {
  WidgetChain._(this._file, this._links) {
    for (final (:node, :layer) in _links) {
      final given = node.argumentList.named;
      layer.parameters.forEach((argument, parameter) {
        if (given[parameter] case final value?) arguments[argument] = value;
      });
    }
  }

  /// The longest chain from [first] inwards, or null if nothing there is worth
  /// a `Container`.
  static WidgetChain? startingAt(
    InstanceCreationExpression first,
    DartFile file,
  ) {
    final nodes = [first];
    var links = _link(nodes, file);
    if (links == null) return null;
    while (true) {
      final child = nodes.last.argumentList.named['child'];
      if (child is! InstanceCreationExpression) break;
      // Only the outermost key can move to the Container.
      if (child.argumentList.named.containsKey('key')) break;
      if (child.importPrefix != first.importPrefix) break;
      final longer = _link([...nodes, child], file);
      if (longer == null) break;
      nodes.add(child);
      links = longer;
    }
    for (var length = links!.length; length > 1; length--) {
      final chain = WidgetChain._(file, _link(nodes.sublist(0, length), file)!);
      if (chain._makeRoomForBorder() && chain._equalsContainer) return chain;
    }
    return null;
  }

  /// Gives each of the [nodes] its place in a `Container`, or returns null if
  /// they are not nested in the order of the [Layer]s.
  static List<_Link>? _link(
    List<InstanceCreationExpression> nodes,
    DartFile file,
  ) {
    final links = <_Link>[];
    var free = Layer.values;
    for (final node in nodes.reversed) {
      // From the inside out, so a Padding is padding before it is margin.
      final index = free.lastIndexWhere((layer) => _fits(node, layer));
      if (index < 0) return null;
      links.insert(0, (node: node, layer: free[index]));
      free = free.sublist(0, index);
    }
    return links;
  }

  static bool _fits(InstanceCreationExpression node, Layer layer) {
    final type = node.constructorName.type;
    // A Container cannot be const, so a const widget is better off alone.
    if (!type.element.isFlutter(layer.widget) || node.isConst) return false;
    if (node.constructorName.name != null) return false;

    final given = node.argumentList.named;
    final position = given['position']?.toSource();
    final expected = layer == Layer.foreground
        ? const {'.foreground', 'DecorationPosition.foreground'}
        : const {null, '.background', 'DecorationPosition.background'};
    return expected.contains(position?.substring(_prefixLength(position))) &&
        layer.arguments.values.any(given.containsKey) &&
        given.keys.every(
          {...layer.parameters.values, 'position', 'key', 'child'}.contains,
        );
  }

  /// The length of the import prefix in `w.DecorationPosition.foreground`.
  static int _prefixLength(String position) {
    final start = position.indexOf('DecorationPosition');
    return start < 0 ? 0 : start;
  }

  final DartFile _file;
  final List<_Link> _links;

  /// The arguments of the `Container`, except `key` and `child`.
  final arguments = <String, Expression>{};

  InstanceCreationExpression get node => _links.first.node;

  Expression? get key => node.argumentList.named['key'];

  Expression? get child => _links.last.node.argumentList.named['child'];

  String get prefix => node.importPrefix;

  /// The names of the widgets, outermost first.
  List<String> get widgets => [for (final link in _links) link.layer.widget];

  /// A `Container` pads its child by the border width, so that part has to be
  /// in the padding already, and is taken out of [arguments].
  bool _makeRoomForBorder() {
    final border = BorderPadding.of(arguments['decoration'], prefix: prefix);
    if (border == null) return false;
    if (border.code == null || child == null) return true;

    final padding = arguments['padding'];
    if (padding == null) return false;
    if (border.isWrittenAs(padding)) {
      arguments.remove('padding');
      return true;
    }
    if (padding
        case MethodInvocation(
          :final target?,
          methodName: SimpleIdentifier(name: 'add'),
          argumentList: ArgumentList(arguments: [final added]),
        )
        when border.isWrittenAs(added.argumentExpression)) {
      arguments['padding'] = target.unParenthesized;
      return true;
    }
    return false;
  }

  bool get _equalsContainer {
    // Container does not allow both.
    if (arguments.containsKey('color') && arguments.containsKey('decoration')) {
      return false;
    }
    // Without a child an unsized Container expands and the widgets do not.
    return !_file.mayBeNull(child) ||
        !_file.mayBeNull(arguments['width']) &&
            !_file.mayBeNull(arguments['height']);
  }
}

extension on InstanceCreationExpression {
  String get importPrefix =>
      constructorName.type.importPrefix?.toSource() ?? '';
}
