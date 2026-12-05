// Actions the content sections can send.
sealed class ContentIntent {
  const ContentIntent();
}

class ContentStarted extends ContentIntent {
  const ContentStarted();
}
