// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:provider/provider.dart';

// Project imports:
import 'package:words625/application/identity_provider.dart';
import 'package:words625/views/profile/widgets/edit_identity_sheet.dart';
import 'package:words625/views/widgets/scene_panel.dart';
import 'package:words625/views/widgets/identicon.dart';
import 'package:words625/views/widgets/maya.dart';
import 'package:words625/views/theme.dart';

/// The learner's own account card.
///
/// Shows the public handle and generated avatar — the same thing everyone else
/// sees — rather than the Google name, email and photo it used to print. See
/// `lib/core/identity.dart` for why.
class AccountWidget extends StatelessWidget {
  const AccountWidget({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final identity = context.watch<IdentityProvider>();
    final handle = identity.handle ?? 'Learner';

    return ScenePanel(
      art: const Maya('wave', size: 80),
      child: Row(
        children: [
          Identicon(seed: identity.avatarSeed ?? handle, size: 60),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  handle,
                  style: Theme.of(context).textTheme.titleLarge,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  style: compactButton,
                  onPressed: () => showEditIdentitySheet(context),
                  icon: const Icon(Icons.edit_rounded, size: 16),
                  label: const Text('Edit'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
