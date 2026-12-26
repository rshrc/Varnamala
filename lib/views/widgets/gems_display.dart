// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:provider/provider.dart';

// Project imports:
import 'package:words625/application/gems_provider.dart';
import 'package:words625/views/widgets/stat_art.dart';
import 'package:words625/views/widgets/stat_count.dart';

class GemsDisplay extends StatelessWidget {
  const GemsDisplay({super.key});

  @override
  Widget build(BuildContext context) => StatCount(
    StatArt.gem,
    tooltip: 'Gems',
    source: context.read<GemsProvider>().gems,
  );
}
