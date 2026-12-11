enum EventColor {
  purple,
  pink,
  blue,
  green,
  orange;

  static EventColor? fromId(String id) {
    for (final color in values) {
      if (color.name == id) {
        return color;
      }
    }
    return null;
  }
}
