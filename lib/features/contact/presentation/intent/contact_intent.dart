// Actions the contact section and the other buttons can send.
sealed class ContactIntent {
  const ContactIntent();
}

class ContactStarted extends ContactIntent {
  const ContactStarted();
}

class NameChanged extends ContactIntent {
  const NameChanged(this.value);
  final String value;
}

class PhoneChanged extends ContactIntent {
  const PhoneChanged(this.value);
  final String value;
}

class ServiceChanged extends ContactIntent {
  const ServiceChanged(this.value);
  final String value;
}

class MessageChanged extends ContactIntent {
  const MessageChanged(this.value);
  final String value;
}

class FormSubmitted extends ContactIntent {
  const FormSubmitted();
}

enum ContactChannel { whatsapp, call, map, email }

class ChannelPressed extends ContactIntent {
  const ChannelPressed(this.channel);
  final ContactChannel channel;
}
