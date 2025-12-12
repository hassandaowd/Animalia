import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import '../../domain/entities/animal.dart';
import '../../domain/usecases/get_animals.dart';
import '../../core/services/tts_service.dart';

part 'animals_event.dart';
part 'animals_state.dart';

class AnimalsBloc extends Bloc<AnimalsEvent, AnimalsState> {
  final GetAnimals getAnimals;
  final TtsService ttsService;

  AnimalsBloc({required this.getAnimals, required this.ttsService})
      : super(AnimalsInitial()) {
    on<FetchAnimalsEvent>(_onFetch);
    on<SpeakAnimalEvent>(_onSpeak);
    on<StopSpeakingEvent>(_onStopSpeaking);
  }

  Future<void> _onFetch(FetchAnimalsEvent event, Emitter<AnimalsState> emit) async {
    emit(AnimalsLoading());
    try {
      final animals = await getAnimals();
      emit(AnimalsLoaded(animals: animals));
    } catch (e) {
      print(e);
      emit(AnimalsError(message: e.toString()));
    }
  }

  Future<void> _onSpeak(SpeakAnimalEvent event, Emitter<AnimalsState> emit) async {
    final current = state;
    if (current is AnimalsLoaded) {
      emit(current.copyWith(isSpeaking: true, speakingAnimalId: event.animal.id));
      final isArabic = event.lang == TtsLang.ar || (event.lang == TtsLang.auto && _looksArabic(event.animal.nameAr));
      final langCode = isArabic ? 'ar-SA' : 'en-US';
      final text = isArabic ? event.animal.nameAr : event.animal.nameEn;
      await ttsService.speak(text, lang: langCode);
      // Keep speaking flag until stop event or TTS finishes.
      emit(current.copyWith(isSpeaking: false, speakingAnimalId: null));
    }
  }

  Future<void> _onStopSpeaking(StopSpeakingEvent event, Emitter<AnimalsState> emit) async {
    final current = state;
    await ttsService.stop();
    if (current is AnimalsLoaded) {
      emit(current.copyWith(isSpeaking: false, speakingAnimalId: null));
    }
  }

  bool _looksArabic(String text) {
    // simple heuristic: presence of Arabic letters
    final arabicRegex = RegExp(r'[\u0600-\u06FF]');
    return arabicRegex.hasMatch(text);
  }
}