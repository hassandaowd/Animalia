import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:kids_animals_app/presentation/pages/splash_screen.dart';

import 'core/network/dio_client.dart';
import 'core/services/tts_service.dart';
import 'data/datasources/animal_remote_data_source.dart';
import 'data/repositories/animal_repository_impl.dart';
import 'domain/usecases/get_animals.dart';
import 'presentation/bloc/animals_bloc.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  const animalsJsonUrl =
      'https://raw.githubusercontent.com/hassandaowd/to_do_tasky/refs/heads/master/assets/animals.json';

  final dioClient = DioClient();
  final remoteDataSource =
  AnimalRemoteDataSourceImpl(dioClient: dioClient, baseUrl: animalsJsonUrl);
  final repository = AnimalRepositoryImpl(remoteDataSource: remoteDataSource);
  final getAnimals = GetAnimals(repository);
  final ttsService = TtsService();

  runApp(MyApp(getAnimals: getAnimals, ttsService: ttsService));
}

class MyApp extends StatelessWidget {
  final GetAnimals getAnimals;
  final TtsService ttsService;
  const MyApp({super.key, required this.getAnimals, required this.ttsService});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
      AnimalsBloc(getAnimals: getAnimals, ttsService: ttsService)
        ..add(FetchAnimalsEvent()),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Animalia for Kids',
        theme: ThemeData(
          primarySwatch: Colors.blue,
          scaffoldBackgroundColor: const Color(0xFFF7FBFF),
          fontFamily: 'Roboto',
        ),
        home: const SplashScreen(),
      ),
    );
  }
}


// https://lottie.host/2ccf7dc1-14e7-4d4d-b87d-1dfddc1f457d/OMk8LJpFAR.json
// https://lottie.host/93813547-7695-4a5e-9b73-c142da010f57/YcD8i7Ck9g.json
// https://lottie.host/616b85a6-7e4e-4368-b6a4-b6f70a6e15a7/oUuPgPbg1U.json