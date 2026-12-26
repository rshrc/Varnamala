// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

// Project imports:
import 'package:words625/core/extensions.dart';
import 'package:words625/core/logger.dart';
import 'package:words625/views/leaderboard/components/league_shield.dart';
import 'package:words625/views/theme.dart';
import 'package:words625/views/widgets/action_card.dart';
import 'package:words625/views/widgets/section_title.dart';
import 'package:words625/views/widgets/stat_art.dart';
import 'package:words625/views/widgets/stat_tile.dart';

class Statistics extends StatefulWidget {
  const Statistics({Key? key}) : super(key: key);

  @override
  State<Statistics> createState() => _StatisticsState();
}

class _StatisticsState extends State<Statistics> {
  String streak = '0';
  String totalXp = '0';
  String gems = '0';
  String league = 'Bronze';
  List<String> languages = [];

  @override
  void initState() {
    super.initState();
    _fetchUserData();
  }

  Future<void> _fetchUserData() async {
    try {
      final currentUser = FirebaseAuth.instance.currentUser;
      if (currentUser == null) return;

      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(currentUser.uid)
          .get();

      if (mounted && userDoc.exists) {
        final userData = userDoc.data() as Map<String, dynamic>;
        setState(() {
          streak = userData['streak']?.toString() ?? '0';
          totalXp = userData['score']?.toString() ?? '0';
          gems = userData['gems']?.toString() ?? '0';
          league = (userData['league'] as String? ?? 'bronze').toTitleCase;
          languages = userData['languages']?.cast<String>() ?? [];
        });
      }
    } catch (e) {
      logger.w('Could not load the profile statistics: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionTitle('Progress'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            spacing: 10,
            children: [
              StatRow([
                StatTile.art(
                  StatArt.streak,
                  value: streak,
                  label: 'Day streak',
                ),
                StatTile.art(StatArt.xp, value: totalXp, label: 'Total XP'),
              ]),
              StatRow([
                StatTile(
                  icon: LeagueShield(league.toLowerCase(), size: 36),
                  accent: LeagueShield.colorOf(league.toLowerCase()),
                  value: league,
                  label: 'League',
                ),
                StatTile.art(StatArt.gem, value: gems, label: 'Gems'),
              ]),
            ],
          ),
        ),
        if (languages.isNotEmpty) ...[
          const SizedBox(height: 5),
          ActionCard(
            icon: Icons.translate_rounded,
            accent: context.appSuccess,
            title: languages.length == 1
                ? '1 language'
                : '${languages.length} languages',
            subtitle: languages.map((lang) => lang.toTitleCase).join(' · '),
          ),
        ],
      ],
    );
  }
}
