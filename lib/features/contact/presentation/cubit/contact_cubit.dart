// Contact logic. Validation and link building live in use cases.
import 'package:osama_marble/core/mvi/mvi_cubit.dart';
import 'package:osama_marble/features/contact/domain/entities/contact_form.dart';
import 'package:osama_marble/features/contact/domain/usecases/build_contact_uri.dart';
import 'package:osama_marble/features/contact/domain/usecases/get_contact_info.dart';
import 'package:osama_marble/features/contact/domain/usecases/validate_contact_form.dart';
import 'package:osama_marble/features/contact/presentation/event/contact_event.dart';
import 'package:osama_marble/features/contact/presentation/intent/contact_intent.dart';
import 'package:osama_marble/features/contact/presentation/state/contact_state.dart';

class ContactCubit extends MviCubit<ContactIntent, ContactState, ContactEvent> {
  ContactCubit(this._getInfo, this._validate, this._buildUri)
    : super(const ContactState()) {
    onIntent(const ContactStarted());
  }

  final GetContactInfo _getInfo;
  final ValidateContactForm _validate;
  final BuildContactUri _buildUri;

  static const _missingNotices = {
    ContactChannel.whatsapp: 'رقم واتساب لم يُضف بعد.',
    ContactChannel.call: 'رقم الهاتف لم يُضف بعد.',
    ContactChannel.map: 'رابط الخريطة لم يُضف بعد.',
    ContactChannel.email: 'البريد الإلكتروني لم يُضف بعد.',
  };

  @override
  void onIntent(ContactIntent intent) {
    switch (intent) {
      case ContactStarted():
        emit(ContactState(info: _getInfo()));
      case NameChanged(:final value):
        _editForm((f) => f.copyWith(name: value));
      case PhoneChanged(:final value):
        _editForm((f) => f.copyWith(phone: value));
      case ServiceChanged(:final value):
        _editForm((f) => f.copyWith(service: value));
      case MessageChanged(:final value):
        _editForm((f) => f.copyWith(message: value));
      case FormSubmitted():
        _submit();
      case ChannelPressed(:final channel):
        _openChannel(channel);
    }
  }

  void _editForm(ContactForm Function(ContactForm) change) {
    final form = change(state.form);
    emit(state.copyWith(form: form, errors: _validate(form)));
  }

  void _submit() {
    final errors = _validate(state.form);
    emit(state.copyWith(errors: errors, showErrors: true));
    if (errors.hasErrors) return;
    _openUri(
      ContactChannel.whatsapp,
      _buildUri.whatsapp(state.info, form: state.form),
    );
  }

  void _openChannel(ContactChannel channel) {
    final uri = switch (channel) {
      ContactChannel.whatsapp => _buildUri.whatsapp(state.info),
      ContactChannel.call => _buildUri.call(state.info),
      ContactChannel.map => _buildUri.map(state.info),
      ContactChannel.email => _buildUri.email(state.info),
    };
    _openUri(channel, uri);
  }

  void _openUri(ContactChannel channel, Uri? uri) {
    sendEvent(
      uri == null ? ShowNotice(_missingNotices[channel]!) : OpenUri(uri),
    );
  }
}
