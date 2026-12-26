// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:streaming_shared_preferences/streaming_shared_preferences.dart';

// Project imports:
import 'package:words625/core/extensions.dart';
import 'package:words625/di/injection.dart';
import 'package:words625/service/locator.dart';
import 'package:words625/views/widgets/app_back_button.dart';

class CharactersAppBar extends StatelessWidget implements PreferredSizeWidget {
  const CharactersAppBar({super.key});

  @override
  Widget build(BuildContext context) {
    return AppBar(
      leading: const AppBackButton(),
      centerTitle: true,
      title: PreferenceBuilder<String>(
        preference: getIt<AppPrefs>().currentLanguage,
        builder: (context, currentLanguage) {
          return Text('${currentLanguage.toTitleCase} script');
        },
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(56);
}
