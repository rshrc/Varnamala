// Signs a headless page in as the demo learner (uid varnamala-demo, "Asha"),
// whose progress is invented, so no real learner ever appears in the ad.
//
// The custom token comes from admin/scripts/demo-account.ts --token, saved
// to build/demo-token.txt. It is exchanged here for a Firebase session, which
// is planted where the Firebase JS SDK keeps it (IndexedDB) before the app
// boots, so the app opens already signed in.
const fs = require('fs');
const path = require('path');

const ROOT = path.join(__dirname, '..', '..', '..');
const TOKEN_FILE = path.join(__dirname, '..', 'build', 'demo-token.txt');

function webApiKey() {
  const options = fs.readFileSync(path.join(ROOT, 'lib/firebase_options.dart'), 'utf8');
  const web = options.slice(options.indexOf('FirebaseOptions web'));
  return web.match(/apiKey:\s*'([^']+)'/)[1];
}

async function session() {
  const token = fs.readFileSync(TOKEN_FILE, 'utf8').split('\n').find((l) => l.startsWith('ey'));
  if (!token) throw new Error('no demo token: run admin/scripts/demo-account.ts --token');
  const apiKey = webApiKey();
  const response = await fetch(
    `https://identitytoolkit.googleapis.com/v1/accounts:signInWithCustomToken?key=${apiKey}`,
    {
      method: 'POST',
      headers: { 'content-type': 'application/json' },
      body: JSON.stringify({ token: token.trim(), returnSecureToken: true }),
    },
  );
  const body = await response.json();
  if (!response.ok) throw new Error(`sign-in refused: ${body.error && body.error.message}`);
  const now = Date.now();
  return {
    key: `firebase:authUser:${apiKey}:[DEFAULT]`,
    user: {
      uid: 'varnamala-demo',
      displayName: 'Asha',
      emailVerified: false,
      isAnonymous: false,
      providerData: [],
      stsTokenManager: {
        refreshToken: body.refreshToken,
        accessToken: body.idToken,
        expirationTime: now + Number(body.expiresIn) * 1000,
      },
      createdAt: String(now),
      lastLoginAt: String(now),
      apiKey,
      appName: '[DEFAULT]',
    },
  };
}

// Course progress the app keeps in localStorage, so the path shows a
// learner part-way through rather than a fresh start.
const PROGRESS = {
  'interactiveProgress.v1.kannada.words.units': 5,
  'interactiveProgress.v1.kannada.basics.units': 6,
  'interactiveProgress.v1.kannada.greetings.units': 6,
  'interactiveProgress.v1.kannada.introductions.units': 3,
};

// Call once per page, before opening the app: it visits the app origin on a
// plain file, plants the session and progress, then leaves the app to boot.
async function signInAsDemoLearner(page, { progress = PROGRESS } = {}) {
  const { key, user } = await session();
  const app = process.env.APP_URL || "http://localhost:7357";
  await page.goto(app + "/manifest.json");
  await page.evaluate(
    ({ key, user, progress }) =>
      new Promise((resolve, reject) => {
        for (const [name, value] of Object.entries(progress)) {
          localStorage.setItem("flutter." + name, JSON.stringify(value));
        }
        const open = indexedDB.open("firebaseLocalStorageDb", 1);
        open.onupgradeneeded = () => open.result.createObjectStore("firebaseLocalStorage", { keyPath: "fbase_key" });
        open.onerror = () => reject(open.error);
        open.onsuccess = () => {
          const tx = open.result.transaction("firebaseLocalStorage", "readwrite");
          tx.objectStore("firebaseLocalStorage").put({ fbase_key: key, value: user });
          tx.oncomplete = () => { open.result.close(); resolve(); };
          tx.onerror = () => reject(tx.error);
        };
      }),
    { key, user, progress },
  );
}

module.exports = { signInAsDemoLearner, PROGRESS };
