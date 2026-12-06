import '../../domain/entities/marble_item.dart';
enum MarbleOrigin { all, local, imported }
class MarbleCatalogState {
  const MarbleCatalogState({this.items = const [], this.origin = MarbleOrigin.all, this.query = '', this.updatedAt, this.loading = false, this.offline = false, this.error});
  final List<MarbleItem> items; final MarbleOrigin origin; final String query; final String? updatedAt; final bool loading, offline; final String? error;
  MarbleCatalogState copyWith({List<MarbleItem>? items, MarbleOrigin? origin, String? query, String? updatedAt, bool? loading, bool? offline, String? error, bool clearError = false}) => MarbleCatalogState(items: items ?? this.items, origin: origin ?? this.origin, query: query ?? this.query, updatedAt: updatedAt ?? this.updatedAt, loading: loading ?? this.loading, offline: offline ?? this.offline, error: clearError ? null : error ?? this.error);
}