import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:words625/core/shared_latest.dart';

/// The signed-in learner's own `users/{uid}` document, watched once for the
/// whole app.
///
/// XP, streak, gems, hearts, league, achievements and the shop all read this
/// one document. Each used to open its own Firestore listener from inside a
/// widget's `build`, so a rebuild of the top bar alone cancelled and reopened
/// four of them, and the counters fell back to a spinner and counted up from
/// zero again. Now there is one listener, and each field is a [select]ion
/// that is kept, replays its last value, and fires only when that field
/// changes.
///
/// Signed out, the document reads as empty, so every field shows its default.
/// Signing in as someone else switches to their document.
class UserDocument {
  UserDocument({FirebaseAuth? auth, FirebaseFirestore? firestore})
    : _auth = auth ?? FirebaseAuth.instance,
      _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  /// The whole document, as a map. Every snapshot is passed on.
  late final SharedLatest<Map<String, dynamic>> document = SharedLatest(
    _watch,
    equals: identical,
  );

  final Map<String, SharedLatest<Object?>> _selections = {};

  /// One field (or anything computed from the document), named so every
  /// caller asking for [name] shares it. [name] must say everything [read]
  /// depends on: `league:tamil`, not `league`.
  SharedLatest<T> select<T>(
    String name,
    T Function(Map<String, dynamic> data) read, {
    bool Function(T a, T b)? equals,
  }) =>
      (_selections[name] ??= SharedLatest<T>(
            () => document.stream.map(read),
            equals: equals,
          ))
          as SharedLatest<T>;

  /// The current user's document, following sign-in and sign-out.
  Stream<Map<String, dynamic>> _watch() {
    StreamSubscription<User?>? account;
    StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? snapshots;
    String? following;
    late final StreamController<Map<String, dynamic>> out;
    out = StreamController(
      onListen: () {
        account = _auth.authStateChanges().listen((user) {
          final uid = user?.uid;
          if (uid != null && uid == following && snapshots != null) return;
          following = uid;
          snapshots?.cancel();
          snapshots = null;
          if (uid == null) {
            out.add(const <String, dynamic>{});
            return;
          }
          snapshots = _firestore
              .collection('users')
              .doc(uid)
              .snapshots()
              .listen(
                (snapshot) => out.add(snapshot.data() ?? const {}),
                onError: out.addError,
              );
        }, onError: out.addError);
      },
      onCancel: () async {
        await snapshots?.cancel();
        await account?.cancel();
        snapshots = null;
        following = null;
      },
    );
    return out.stream;
  }
}
