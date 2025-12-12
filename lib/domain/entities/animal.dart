import 'package:equatable/equatable.dart';

class Animal extends Equatable {
  final int id;
  final String nameEn;
  final String nameAr;
  final String soundNameEn;
  final String soundNameAr;
  final String imageUrl;
  final String soundUrl;

  const Animal({
    required this.id,
    required this.nameEn,
    required this.nameAr,
    required this.soundNameEn,
    required this.soundNameAr,
    required this.imageUrl,
    required this.soundUrl,
  });

  @override
  List<Object?> get props =>
      [id, nameEn, nameAr, soundNameEn, soundNameAr, imageUrl, soundUrl];
}