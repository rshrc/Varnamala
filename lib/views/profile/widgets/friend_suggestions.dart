// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
// Project imports:
import 'package:words625/core/identity.dart';
import 'package:words625/views/profile/widgets/follow_button.dart';
import 'package:words625/views/theme.dart';
import 'package:words625/views/widgets/identicon.dart';
import 'package:words625/views/widgets/section_title.dart';

/// A row of learners to follow.
///
/// Fetched once per visit, a bounded handful, and shuffled once. It used to
/// stream the entire `users` collection - every learner's document, live,
/// growing with the user base - and reshuffle the row whenever anyone
/// anywhere earned XP, so the cards jumped about under the reader's thumb.
class FriendSuggestions extends StatefulWidget {
  const FriendSuggestions({Key? key}) : super(key: key);

  /// How many learners are fetched to pick from.
  static const pool = 24;

  @override
  State<FriendSuggestions> createState() => _FriendSuggestionsState();
}

class _FriendSuggestionsState extends State<FriendSuggestions> {
  late final Future<List<QueryDocumentSnapshot<Map<String, dynamic>>>>
  _suggestions = _fetch();

  /// The most active learners, minus the reader, in a random order that
  /// holds for the visit.
  Future<List<QueryDocumentSnapshot<Map<String, dynamic>>>> _fetch() async {
    final snapshot = await FirebaseFirestore.instance
        .collection('users')
        .orderBy('score', descending: true)
        .limit(FriendSuggestions.pool)
        .get();
    final me = FirebaseAuth.instance.currentUser?.uid;
    return [
      for (final doc in snapshot.docs)
        if (doc.id != me) doc,
    ]..shuffle();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionTitle('Friend suggestions'),
        SizedBox(
          height: 136 + MediaQuery.textScalerOf(context).scale(40),
          child:
              FutureBuilder<List<QueryDocumentSnapshot<Map<String, dynamic>>>>(
                future: _suggestions,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return Center(
                      child: CircularProgressIndicator(
                        color: context.appAccent,
                        strokeWidth: 3,
                      ),
                    );
                  }

                  final friends = snapshot.data ?? const [];
                  if (friends.isEmpty) {
                    return Center(
                      child: Text(
                        'No suggestions yet',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    );
                  }

                  return ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    itemCount: friends.length,
                    itemBuilder: (context, index) {
                      final friendData = friends[index].data();
                      final targetUserId = friends[index].id;

                      return _FriendCard(
                        image: friendData['avatarSeed'] ?? targetUserId,
                        name: displayHandle(
                          storedHandle: friendData['handle'] as String?,
                          userId: targetUserId,
                        ),
                        targetUserId: targetUserId,
                      );
                    },
                  );
                },
              ),
        ),
      ],
    );
  }
}

class _FriendCard extends StatelessWidget {
  final String image;
  final String name;
  final String targetUserId;

  const _FriendCard({
    required this.image,
    required this.name,
    required this.targetUserId,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 148,
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(10, 14, 10, 15),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Identicon(seed: image.isEmpty ? name : image, size: 52),
              Text(
                name,
                style: Theme.of(context).textTheme.titleSmall,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              FollowButton(
                targetUserId: targetUserId,
                targetUserName: name,
                targetUserProfileImage: image,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
