/// A face to hold between words. The Hero rig's neutral mouth is a broad
/// grin, so listening uses the closed lip shape with independent brows.
enum StoryExpression {
  listening('neutral'),
  wary('sad'),
  skeptical('smug'),
  firm('angry'),
  startled('shock'),
  smile('neutral', mouth: 'auto'),
  amused('happy', mouth: 'auto'),
  pleased('smug', mouth: 'auto'),
  stunned('shock', mouth: 'auto');

  const StoryExpression(this.emotion, {this.mouth = 'closed'});

  final String emotion;
  final String mouth;
}
