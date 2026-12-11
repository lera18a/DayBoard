/// Interest categories exposed in the profile.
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
}
