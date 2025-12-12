import 'dart:convert';

import 'package:dio/dio.dart';
import '../../core/errors/exceptions.dart';
import '../../core/network/dio_client.dart';
import '../models/animal_model.dart';

abstract class AnimalRemoteDataSource {
  Future<List<AnimalModel>> fetchAnimals();
}

class AnimalRemoteDataSourceImpl implements AnimalRemoteDataSource {
  final DioClient dioClient;
  final String baseUrl; // full URL to JSON endpoint

  AnimalRemoteDataSourceImpl({required this.dioClient, required this.baseUrl});

  @override
  Future<List<AnimalModel>> fetchAnimals() async {
    try {
      final response = await dioClient.get(baseUrl);
      print(baseUrl);
      if (response.statusCode == 200) {
        // print(response.toString());
        final data = response.data;
        print(data.toString());
        // print()
        // Accept both top-level array or object { "animals": [ ... ] }
        Animals animals = Animals.fromJson(json.decode(data));


        return animals.animals;
        // rawList
        //     .map((e) => AnimalModel.fromJson(Map<String, dynamic>.from(e)))
        //     .toList();
      } else {
        print(response.toString());
        throw ServerException('Status code: ${response.statusCode}');
      }
    } on DioException catch (e) {
      print('1'+e.toString());
      throw ServerException(e.message ?? 'Dio error');
    } catch (e) {
      print('2'+e.toString());
      throw ServerException(e.toString());
    }
  }
}