import 'package:flutter/material.dart';

import 'package:provider/provider.dart';
import 'package:words625/application/language_provider.dart';
import 'package:words625/core/language_info.dart';
import 'package:words625/core/language_region.dart';
import 'package:words625/views/theme.dart';

/// An expansion tile backed by a sliver grid, so the picker has a single
/// scroll position and only builds the cards near the viewport.
class LanguageRegionTile extends StatefulWidget {
  const LanguageRegionTile({
    required this.region,
    required this.count,
    required this.grid,
    required this.itemBuilder,
    this.upcoming = false,
    super.key,
  });

  final LanguageRegion region;
  final int count;
  final SliverGridDelegate grid;
  final IndexedWidgetBuilder itemBuilder;
  final bool upcoming;

  @override
  State<LanguageRegionTile> createState() => _LanguageRegionTileState();
}

class _LanguageRegionTileState extends State<LanguageRegionTile> {
  bool _expanded = true;

  @override
  Widget build(BuildContext context) {
    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(child: Builder(builder: _header)),
        if (_expanded)
          SliverPadding(
            padding: const EdgeInsets.only(bottom: 16),
            sliver: SliverGrid.builder(
              gridDelegate: widget.grid,
              itemCount: widget.count,
              itemBuilder: widget.itemBuilder,
            ),
          ),
      ],
    );
  }

  Widget _header(BuildContext context) {
    // Only update the affected headers and cards when a learner picks a language.
    final selected = widget.upcoming
        ? null
        : context.select<LanguageProvider, String?>((state) {
            if (!state.canConfirmSelection) return null;
            final info = languageInfo(state.selectedLanguage);
            return info.group == widget.region ? info.englishName : null;
          });
    final accent = context.appAccent;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Semantics(
        header: true,
        expanded: _expanded,
        child: Material(
          color: context.appTint(accent),
          borderRadius: BorderRadius.circular(AppRadius.medium),
          clipBehavior: Clip.antiAlias,
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 14),
            title: Text(
              widget.region.label,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            subtitle: !_expanded && selected != null
                ? Text('Selected · $selected')
                : null,
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (selected != null) ...[
                  Icon(Icons.check_circle_rounded, color: accent, size: 18),
                  const SizedBox(width: 8),
                ],
                Text(
                  '${widget.count}',
                  style: Theme.of(context).textTheme.labelLarge,
                ),
                const SizedBox(width: 8),
                AnimatedRotation(
                  turns: _expanded ? .5 : 0,
                  duration: MediaQuery.disableAnimationsOf(context)
                      ? Duration.zero
                      : const Duration(milliseconds: 180),
                  child: const Icon(Icons.expand_more_rounded),
                ),
              ],
            ),
            onTap: () => setState(() => _expanded = !_expanded),
          ),
        ),
      ),
    );
  }
}
