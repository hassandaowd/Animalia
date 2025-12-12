part of 'animals_bloc.dart';

abstract class AnimalsState extends Equatable {
  @override
  List<Object?> get props => [];
}

class AnimalsInitial extends AnimalsState {}

class AnimalsLoading extends AnimalsState {}

class AnimalsLoaded extends AnimalsState {
  final List<Animal> animals;
  final bool isSpeaking;
  final int? speakingAnimalId;

  AnimalsLoaded({
    required this.animals,
    this.isSpeaking = false,
    this.speakingAnimalId,
  });

  AnimalsLoaded copyWith({
    List<Animal>? animals,
    bool? isSpeaking,
    int? speakingAnimalId,
  }) {
    return AnimalsLoaded(
      animals: animals ?? this.animals,
      isSpeaking: isSpeaking ?? this.isSpeaking,
      speakingAnimalId: speakingAnimalId,
    );
  }

  @override
  List<Object?> get props => [animals, isSpeaking, speakingAnimalId];
}

class AnimalsError extends AnimalsState {
  final String message;
  AnimalsError({required this.message});

  @override
  List<Object?> get props => [message];
}