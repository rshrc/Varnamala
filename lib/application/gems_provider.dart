// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:words625/core/shared_latest.dart';
import 'package:words625/di/injection.dart';
import 'package:words625/service/user_document.dart';
import 'package:injectable/injectable.dart';

enum GemEvent {
  lessonComplete(5),
  perfectLesson(10),
  streakMilestone7(50),
  streakMilestone30(200),
  streakMilestone100(500),
  achievementUnlock(25),
  leaguePromotion(100);

  final int amount;
  const GemEvent(this.amount);
}

enum CommunityAction {
  follow(40),
  validatedShare(75);

  final int reward;
  const CommunityAction(this.reward);
}

@injectable
class GemsProvider extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// The learner's gems, live. Shared and kept (see [UserDocument]).
  SharedLatest<int> get gems =>
      getIt<UserDocument>().select('gems', (data) => _readGems(data['gems']));

  Stream<int> getGemsStream() => gems.stream;

  static int _readGems(Object? value) => value is num ? value.toInt() : 0;

  Future<void> ensureGemsInitialized() async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return;

    // Only a missing field is set. Writing 0 unconditionally, as this once
    // did, wiped every learner's gems each time the home page opened.
    final docRef = _firestore.collection('users').doc(userId);
    final doc = await docRef.get();
    if (doc.data()?['gems'] is num) return;
    await docRef.set({'gems': 0}, SetOptions(merge: true));
  }

  Future<void> earnGems(GemEvent event) async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return;

    await _firestore.collection('users').doc(userId).update({
      'gems': FieldValue.increment(event.amount),
    });
    notifyListeners();
  }

  Future<bool> claimCommunityReward(CommunityAction action) async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return false;

    final docRef = _firestore.collection('users').doc(userId);

    final success = await _firestore.runTransaction<bool>((transaction) async {
      final doc = await transaction.get(docRef);
      if (!doc.exists) return false;

      final data = doc.data() ?? <String, dynamic>{};
      final gems = _readInt(data['gems'], 0);
      final updates = <String, dynamic>{};

      switch (action) {
        case CommunityAction.follow:
          final followRewardClaimed =
              data['followRewardClaimed'] as bool? ?? false;
          if (followRewardClaimed) return false;
          updates['followRewardClaimed'] = true;
          break;
        case CommunityAction.validatedShare:
          final validatedShareCount = _readInt(data['validatedShareCount'], 0);
          final claimedShareCount = _readInt(data['claimedShareCount'], 0);
          if (validatedShareCount <= claimedShareCount) return false;
          updates['claimedShareCount'] = claimedShareCount + 1;
          break;
      }

      updates['gems'] = gems + action.reward;
      transaction.update(docRef, updates);
      return true;
    });

    if (success) notifyListeners();
    return success;
  }

  int _readInt(dynamic value, int fallback) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return fallback;
  }
}
