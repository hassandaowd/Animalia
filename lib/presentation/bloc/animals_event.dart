part of 'animals_bloc.dart';

enum TtsLang { en, ar, auto }

abstract class AnimalsEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class FetchAnimalsEvent extends AnimalsEvent {}

class SpeakAnimalEvent extends AnimalsEvent {
  final Animal animal;
  final TtsLang lang;
  SpeakAnimalEvent({required this.animal, this.lang = TtsLang.auto});

  @override
  List<Object?> get props => [animal, lang];
}

class StopSpeakingEvent extends AnimalsEvent {}