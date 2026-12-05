// One-shot results: open a link or tell the visitor something.
sealed class ContactEvent {
  const ContactEvent();
}

class OpenUri extends ContactEvent {
  const OpenUri(this.uri);
  final Uri uri;
}

class ShowNotice extends ContactEvent {
  const ShowNotice(this.text);
  final String text;
}
