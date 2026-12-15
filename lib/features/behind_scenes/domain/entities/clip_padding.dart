// Some clips were cut into a 1280x720 file with the phone's portrait film in
// the middle and black down both sides. The film is the only picture there is,
// so the player can show it at full size on a phone and let the black fall
// outside the screen.
class ClipPadding {
  ClipPadding._();

  /// The real picture inside those files: 406 wide, the full 720 high, at
  /// x = 436.
  static const bandAspect = 406 / 720;

  /// Clips 01-10 carry the black bars; the later ones are already cut to the
  /// film alone.
  static const _banded = <int>{1, 2, 3, 4, 5, 6, 7, 8, 9, 10};

  /// Whether [number]'s file has black bars down each side of the picture.
  static bool hasBars(int number) => _banded.contains(number);
}
