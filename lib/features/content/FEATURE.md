# content

Static texts for Services, the scope strip and Process, plus the (still empty) Pricing list. Services and scope come from the owner's own words: supply, installation, finishing, consultations; walls, floors, stairs, kitchens, fireplaces, waterfalls.

Clean architecture
- `domain/entities`: `ServiceItem`, `ProcessStep`, `PriceItem`, `SiteContent` (`services`, `scope`, `steps`, `prices`)
- `domain/repositories/site_content_repository.dart`: interface
- `domain/usecases/get_site_content.dart`
- `data/repositories/site_content_repository_impl.dart`: the texts. Prices list is empty on purpose; add `PriceItem`s there and the Pricing section shows them.

MVI flow: `ContentStarted` intent -> `ContentCubit` -> `ContentState(content)`. No events (`Never`).

- Services, Process and Pricing inherit alternating static marble section backgrounds; service list labels use Alexandria medium at 21 px.
