// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import 'package:words625/core/responsive.dart';
import 'package:words625/views/home/components/home_destinations.dart';
import 'package:words625/views/theme.dart';

class BottomNavigator extends StatelessWidget {
  final ValueChanged<int> onPress;
  final int currentIndex;

  const BottomNavigator({
    required this.currentIndex,
    required this.onPress,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final compact =
        MediaQuery.sizeOf(context).width < 375 ||
        MediaQuery.textScalerOf(context).scale(12) > 14;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.appSurface,
        border: Border(top: BorderSide(color: context.appBorder, width: 1.5)),
      ),
      child: Align(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: ContentWidth.column),
          child: NavigationBar(
            selectedIndex: currentIndex,
            onDestinationSelected: onPress,
            labelBehavior: compact
                ? NavigationDestinationLabelBehavior.onlyShowSelected
                : NavigationDestinationLabelBehavior.alwaysShow,
            destinations: [
              for (final destination in HomeDestination.values)
                NavigationDestination(
                  icon: destination.icon(),
                  label: destination.label,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
