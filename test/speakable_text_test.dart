import 'package:flutter_test/flutter_test.dart';
import 'package:words625/core/speakable_text.dart';

void main() {
  group('speakableText', () {
    test('a trailing-off is not read out as dots', () {
      expect(speakableText('ಸರಿ... ಆರು.'), 'ಸರಿ, ಆರು.');
      expect(speakableText('ரொம்ப மெதுவா...'), 'ரொம்ப மெதுவா');
      expect(speakableText('ನೀವು…'), 'ನೀವು');
      expect(speakableText('தமிழ்... தெரியாது.'), 'தமிழ், தெரியாது.');
    });

    test('"?!" and "!!" are one mark', () {
      expect(speakableText('ಹತ್ತು ತಿಂಗಳಾ?!'), 'ಹತ್ತು ತಿಂಗಳಾ?');
      expect(speakableText('इरुनूरा!?'), 'इरुनूरा?');
      expect(speakableText('வா!!!'), 'வா!');
    });

    test('quotes, brackets and spaced dashes go; hyphens in words stay', () {
      expect(speakableText('"ಬನ್ನಿ" (ಒಳಗೆ)'), 'ಬನ್ನಿ ಒಳಗೆ');
      expect(speakableText('ಹೌದು - ಹತ್ತು'), 'ಹೌದು, ಹತ್ತು');
      expect(speakableText('ಕಪ್ಪು-ಕಂದು'), 'ಕಪ್ಪು-ಕಂದು');
    });

    test('ordinary sentences are left alone', () {
      const line = 'ನಿಮ್ಮ ಹೆಸರು ಏನು? ನನ್ನ ಹೆಸರು ರವಿ.';
      expect(speakableText(line), line);
    });
  });
}
