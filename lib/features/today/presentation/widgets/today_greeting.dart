/// Greeting copy and daily quotes for the Today home hero.
abstract final class TodayGreeting {
  static String firstName(String displayName) {
    final trimmed = displayName.trim();
    if (trimmed.isEmpty) return 'there';
    return trimmed.split(RegExp(r'\s+')).first;
  }

  static String timeGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  static String quoteForToday() {
    const quotes = [
      'Every moment you capture is a story worth telling.',
      'Today is yours — make it echo.',
      'Small memories become the loudest echoes.',
      'Be present. The best stories happen when you show up.',
      'Your day doesn\'t need to be perfect to be worth sharing.',
      'Capture the feeling, not just the frame.',
      'Life moves fast — pause and save something beautiful.',
      'One photo can hold a whole chapter.',
      'The ordinary moments are often the most magical.',
      'Start where you are. Share what you feel.',
      'Your perspective is unique — let people see it.',
      'Today\'s vibe is tomorrow\'s memory.',
      'Keep what matters. Let the rest fade.',
      'A little joy goes a long way.',
      'You don\'t need a reason to document a good day.',
      'Make today something future-you will smile at.',
      'Real beats polished. Always.',
      'Notice the light, the laugh, the little things.',
      'Your feed is your diary — write it honestly.',
      'Some days are quiet. That\'s worth remembering too.',
      'Collect moments, not things.',
      'The best content is how you actually felt.',
      'Show up for yourself today.',
      'Let today be soft, loud, or in between — just be you.',
      'Every sunset is a free masterpiece.',
      'Gratitude turns a normal day into a gift.',
      'You are the main character of today.',
      'Breathe in. Snap out. Move on smiling.',
      'What you share might brighten someone\'s whole day.',
      'Keep going — you\'re building something beautiful.',
      'Trust the process. Trust the pause.',
    ];
    final now = DateTime.now();
    final dayOfYear = now.difference(DateTime(now.year)).inDays;
    return quotes[dayOfYear % quotes.length];
  }

  static String subtitle({required int postCount, required String displayName}) {
    final name = firstName(displayName);
    if (postCount == 0) {
      return '$name, your 24h canvas is waiting.';
    }
    final countLabel = '$postCount moment${postCount == 1 ? '' : 's'} live today';
    return '$countLabel · keep the streak going, $name.';
  }
}
