// The French alphabet with each letter's name, as a teacher in France spells
// a word aloud: bé, cé, dé... French counts no extra letters; accents and the
// cedilla ride on these.

Map<String, String> frenchSounds = {...frenchVowels, ...frenchConsonants};

Map<String, String> frenchVowels = {
  'A': 'a',
  'E': 'e',
  'I': 'i',
  'O': 'o',
  'U': 'u',
  'Y': 'i grec',
};

Map<String, String> frenchConsonants = {
  'B': 'bé',
  'C': 'cé',
  'D': 'dé',
  'F': 'effe',
  'G': 'gé',
  'H': 'hache',
  'J': 'ji',
  'K': 'ka',
  'L': 'elle',
  'M': 'emme',
  'N': 'enne',
  'P': 'pé',
  'Q': 'qu',
  'R': 'erre',
  'S': 'esse',
  'T': 'té',
  'V': 'vé',
  'W': 'double vé',
  'X': 'ixe',
  'Z': 'zède',
};
