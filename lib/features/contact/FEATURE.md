# contact

WhatsApp / call / map buttons and the short form (name, phone, service, message).

- Intent: field changes, `FormSubmitted`, `ChannelPressed`
- State: `ContactState` (info, form, errors, showErrors)
- Event: `OpenUri` (launch a link), `ShowNotice` (message to the visitor)
- Use cases: `GetContactInfo`, `ValidateContactForm` (all validation), `BuildContactUri` (wa.me / tel / map links)
- Data: `contact_repository_impl.dart`. WhatsApp number, phone, address and map link are empty on purpose. While empty, buttons show a notice and no link is opened. Fill the four fields there when real values arrive.

## Theme

- The contact home section inherits the static marble section background and Alexandria typography from the site theme.
