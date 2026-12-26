// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

// Project imports:
import 'package:words625/core/identity.dart';
import 'package:words625/views/widgets/identicon.dart';
import 'package:words625/views/widgets/section_title.dart';

class SocialFriends extends StatelessWidget {
  const SocialFriends({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionTitle('Friends'),
        Card(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          clipBehavior: Clip.antiAlias,
          child: SizedBox(
            height: 300,
            child: StreamBuilder<User?>(
              stream: FirebaseAuth.instance.authStateChanges(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting &&
                    !snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final user = snapshot.data;
                if (user == null) {
                  return const Center(
                    child: Text('Please sign in to view friends'),
                  );
                }

                return DefaultTabController(
                  length: 2,
                  child: Column(
                    children: [
                      const TabBar(
                        tabs: [
                          Tab(text: 'Following'),
                          Tab(text: 'Followers'),
                        ],
                      ),
                      Expanded(
                        child: TabBarView(
                          children: [
                            _PeopleList(
                              userId: user.uid,
                              collection: 'following',
                              emptyLabel: 'Not following anyone yet',
                            ),
                            _PeopleList(
                              userId: user.uid,
                              collection: 'followers',
                              emptyLabel: 'No followers yet',
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

/// One of the learner's two lists of people, loaded a page at a time.
class _PeopleList extends StatefulWidget {
  const _PeopleList({
    required this.userId,
    required this.collection,
    required this.emptyLabel,
  });

  final String userId;

  /// `following` or `followers`, under the learner's document.
  final String collection;
  final String emptyLabel;

  @override
  State<_PeopleList> createState() => _PeopleListState();
}

class _PeopleListState extends State<_PeopleList> {
  static const _pageSize = 10;

  final ScrollController _scrollController = ScrollController();
  final List<QueryDocumentSnapshot<Map<String, dynamic>>> _people = [];
  bool _isLoading = false;
  bool _hasMore = true;

  @override
  void initState() {
    super.initState();
    _fetch();
    _scrollController.addListener(() {
      if (_scrollController.position.extentAfter < 200) _fetch();
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _fetch() async {
    if (_isLoading || !_hasMore) return;
    setState(() => _isLoading = true);

    var query = FirebaseFirestore.instance
        .collection('users')
        .doc(widget.userId)
        .collection(widget.collection)
        .orderBy('followedAt')
        .limit(_pageSize);
    if (_people.isNotEmpty) query = query.startAfterDocument(_people.last);

    final page = await query.get();
    if (!mounted) return;
    setState(() {
      _people.addAll(page.docs);
      _hasMore = page.docs.length == _pageSize;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_people.isEmpty && !_isLoading) {
      return Center(
        child: Text(
          widget.emptyLabel,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      );
    }

    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.symmetric(vertical: 6),
      itemCount: _people.length + (_isLoading ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == _people.length) {
          return const Padding(
            padding: EdgeInsets.all(16),
            child: Center(child: CircularProgressIndicator()),
          );
        }
        final person = _people[index];
        return ListTile(
          leading: Identicon(
            seed: person.data()['avatarSeed'] as String? ?? person.id,
            size: 40,
          ),
          title: Text(
            displayHandle(
              storedHandle: person.data()['handle'] as String?,
              userId: person.id,
            ),
            style: Theme.of(context).textTheme.titleMedium,
          ),
        );
      },
    );
  }
}
