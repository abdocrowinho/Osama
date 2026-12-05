// Holds the static content state. Nothing is mapped or filtered here.
import 'package:osama_marble/core/mvi/mvi_cubit.dart';
import 'package:osama_marble/features/content/domain/usecases/get_site_content.dart';
import 'package:osama_marble/features/content/presentation/intent/content_intent.dart';
import 'package:osama_marble/features/content/presentation/state/content_state.dart';

class ContentCubit extends MviCubit<ContentIntent, ContentState, Never> {
  ContentCubit(this._getSiteContent) : super(const ContentState()) {
    onIntent(const ContentStarted());
  }

  final GetSiteContent _getSiteContent;

  @override
  void onIntent(ContentIntent intent) {
    switch (intent) {
      case ContentStarted():
        emit(ContentState(content: _getSiteContent()));
    }
  }
}
