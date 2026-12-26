/**
 * The demo learner the marketing footage is filmed with: an invented person
 * with invented progress, kept off every real leaderboard
 * (`excludedFromLeagues`), so no real learner's name or data is filmed.
 *
 *   bun run scripts/demo-account.ts            # create or refresh it
 *   bun run scripts/demo-account.ts --token    # also print a sign-in token
 *
 * Refreshing resets the streak date to today, so the streak still shows.
 * --token prints a one-hour custom token for the recorder to sign in with.
 */
import { FieldValue, Timestamp } from "firebase-admin/firestore";
import { initializeApp } from "firebase-admin/app";
import { getAuth } from "firebase-admin/auth";
import { scriptAuth, scriptCredential, scriptFirestore, scriptProjectId } from "./firebase-admin.ts";

const uid = "varnamala-demo";
const name = "Asha";

try {
  await scriptAuth.getUser(uid);
  await scriptAuth.updateUser(uid, { displayName: name });
} catch {
  await scriptAuth.createUser({ uid, displayName: name });
}

const now = new Date();
await scriptFirestore().collection("users").doc(uid).set(
  {
    name,
    profileImage: "default_image_url",
    preferredLanguage: "kannada",
    languages: ["kannada"],
    excludedFromLeagues: true,
    streak: 47,
    lastStreakDate: Timestamp.fromDate(now),
    score: 3120,
    gems: 460,
    hearts: 5,
    heartsRefillAt: null,
    streakFreezes: 2,
    streakFreezeActive: false,
    league: "gold",
    leagueXp: 410,
    leagueByLanguage: { kannada: "gold" },
    leagueXpByLanguage: { kannada: 410 },
    leagueJoinedAt: Timestamp.fromDate(now),
    achievements: ["first-steps", "apprentice", "scholar", "regular", "fortnight", "flawless-run", "day-one", "early-days"],
    dailyXpGoal: 50,
    dailyXpEarned: 35,
    lastDailyReset: now.toISOString(),
    lessonsCompleted: 64,
    perfectLessons: 21,
    streakWasBroken: false,
    streakRepairRequired: false,
    streakRepairProgress: 0,
    streakRepairTarget: 100,
    streakBeforeBreak: 0,
    followRewardClaimed: false,
    validatedShareCount: 0,
    claimedShareCount: 0,
    updatedAt: FieldValue.serverTimestamp(),
  },
  { merge: true },
);
console.log(`demo learner ${uid} (${name}) is ready`);

if (process.argv.includes("--token")) {
  // The CLI login cannot sign tokens itself; IAM signs as the project's
  // Firebase Admin service account (needs the IAM Credentials API on).
  const signer = initializeApp(
    {
      credential: scriptCredential(),
      projectId: scriptProjectId,
      serviceAccountId: `firebase-adminsdk-qumf5@${scriptProjectId}.iam.gserviceaccount.com`,
    },
    "token-signer",
  );
  console.log(await getAuth(signer).createCustomToken(uid));
}
