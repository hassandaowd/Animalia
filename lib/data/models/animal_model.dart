import 'dart:convert';

import '../../domain/entities/animal.dart';

Animals animalsFromJson(String str) => Animals.fromJson(json.decode(str));

class Animals{
 final  List<AnimalModel> animals;
 Animals({required this.animals});

 factory Animals.fromJson(Map<String, dynamic> json) {
   return Animals(
     animals: List<AnimalModel>.from(json["animals"].map((x) => AnimalModel.fromJson(x))),
   );
 }

 Map<String, dynamic> toJson() => {
   'animals': animals
 };

}
class AnimalModel {
  final int id;
  final String nameEn;
  final String nameAr;
  final String soundNameEn;
  final String soundNameAr;
  final String imageUrl;
  final String soundUrl;

  AnimalModel({
    required this.id,
    required this.nameEn,
    required this.nameAr,
    required this.soundNameEn,
    required this.soundNameAr,
    required this.imageUrl,
    required this.soundUrl,
  });

  factory AnimalModel.fromJson(Map<String, dynamic> json) {
    return AnimalModel(
      id: json['id'] as int,
      nameEn: json['name_en'] as String,
      nameAr: json['name_ar'] as String,
      soundNameEn: json['sound_name_en'] as String,
      soundNameAr: json['sound_name_ar'] as String,
      imageUrl: json['image_url'] as String,
      soundUrl: json['sound_url'] as String,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name_en': nameEn,
    'name_ar': nameAr,
    'sound_name_en': soundNameEn,
    'sound_name_ar': soundNameAr,
    'image_url': imageUrl,
    'sound_url': soundUrl,
  };

  Animal toEntity() {
    return Animal(
      id: id,
      nameEn: nameEn,
      nameAr: nameAr,
      soundNameEn: soundNameEn,
      soundNameAr: soundNameAr,
      imageUrl: imageUrl,
      soundUrl: soundUrl,
    );
  }
}