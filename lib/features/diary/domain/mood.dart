class Mood {
  const Mood._();

  static const List<String> emojis = ['😞', '😕', '😐', '🙂', '😄'];
  static const List<String> labels = ['Awful', 'Bad', 'Okay', 'Good', 'Great'];

  static String? emojiFor(int? value) {
    if (value == null || value < 0 || value >= emojis.length) {
      return null;
    }
    return emojis[value];
  }
}
