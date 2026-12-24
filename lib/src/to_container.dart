import 'package:analyzer/dart/analysis/results.dart';
import 'package:uncontainer/rewriting.dart';

import 'container_collector.dart';

/// Collects nested widgets in [unit] into a `Container` where that does not
/// change the layout.
Conversion toContainer(ResolvedUnitResult unit) =>
    ContainerCollector(DartFile.resolved(unit)).convert();
