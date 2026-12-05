// Moves the lightbox selection by one photo, wrapping around the ends.
class StepWorkSelection {
  const StepWorkSelection();

  int call({required int current, required int delta, required int count}) {
    if (count == 0) return 0;
    return (current + delta + count) % count;
  }
}
