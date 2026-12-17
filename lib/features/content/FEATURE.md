# content

Static texts for Services, the scope strip and Process, plus the (still empty) Pricing list. Services and scope come from the owner's own words: supply, installation, finishing, consultations; walls, floors, stairs, kitchens, fireplaces, waterfalls.

Clean architecture
- `domain/entities`: `ServiceItem`, `ProcessStep`, `PriceItem`, `SiteContent` (`services`, `scope`, `steps`, `prices`)
- `domain/repositories/site_content_repository.dart`: interface
- `domain/usecases/get_site_content.dart`
- `data/repositories/site_content_repository_impl.dart`: the texts. Prices list is empty on purpose; add `PriceItem`s there and the Pricing section shows them.

Services presentation
- `presentation/widgets/services_section.dart` uses the existing `ScrollOffsetScope` page notifier to pin a viewport while the visitor scrolls through the service sequence.
- `presentation/widgets/services_library_stage.dart` renders the image slabs, service copy and reduced-motion fallback.
- Each incoming service image is fetched by the existing `WorkPhoto` widget from the works API; service copy and photo numbers remain sourced from the existing `ServiceItem` data.
- The transition is painted with clipped vertical image slabs and scroll-derived transforms. No GSAP, JavaScript bridge, extra animation ticker, package, or duplicate API request is introduced by the section.
- Mobile uses fewer slabs and smaller image decode targets. Reduced-motion settings fall back to a static responsive service list.

MVI flow: `ContentStarted` intent -> `ContentCubit` -> `ContentState(content)`. No events (`Never`).
