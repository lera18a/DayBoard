/// Interest categories exposed in the profile and used for news ranking.
///
/// The current news categories are aligned with the Currents API taxonomy.
enum Interest {
  technology('technology'),
  business('business'),
  science('science'),
  health('health'),
  sports('sports'),
  entertainment('entertainment'),
  politics('politics'),
  world('world'),
  finance('finance'),
  lifestyle('lifestyle'),
  food('food'),
  gaming('game');

  const Interest(this.currentsCategory);

  /// Category name sent to Currents API.
  final String currentsCategory;

  /// Three interests preselected for a new profile.
  static const Set<Interest> defaults = <Interest>{
    Interest.technology,
    Interest.science,
    Interest.entertainment,
  };

  static Interest? fromId(String id) {
    for (final interest in values) {
      if (interest.name == id) {
        return interest;
      }
    }
    return null;
  }

  /// Maps a Currents category to an interest.
  static Interest? fromCurrentsCategory(String category) {
    return switch (category.trim().toLowerCase()) {
      'technology' || 'programming' => Interest.technology,
      'business' => Interest.business,
      'science' || 'academia' => Interest.science,
      'health' => Interest.health,
      'sports' => Interest.sports,
      'entertainment' => Interest.entertainment,
      'politics' => Interest.politics,
      'world' || 'regional' => Interest.world,
      'finance' => Interest.finance,
      'lifestyle' => Interest.lifestyle,
      'food' => Interest.food,
      'game' || 'gaming' => Interest.gaming,
      _ => null,
    };
  }
}
