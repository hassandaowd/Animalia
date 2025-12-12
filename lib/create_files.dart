import 'dart:io';

void main() {
  final structure = {
    'lib/core/errors': ['exceptions.dart'],
    'lib/core/network': ['dio_client.dart'],
    'lib/data/datasources': ['animal_remote_data_source.dart'],
    'lib/data/models': ['animal_model.dart', 'animal_model.g.dart'],
    'lib/data/repositories': ['animal_repository_impl.dart'],
    'lib/domain/entities': ['animal.dart'],
    'lib/domain/repositories': ['animal_repository.dart'],
    'lib/domain/usecases': ['get_animals.dart'],
    'lib/presentation/bloc': ['animals_bloc.dart'],
    'lib/presentation/pages': [
      'animals_list_page.dart',
      'animal_detail_page.dart'
    ],
    'lib/presentation/widgets': ['sound_meter.dart'],
    'lib': ['main.dart'],
    '.': ['pubspec.yaml'],
  };

  structure.forEach((path, files) {
    final dir = Directory(path);
    if (!dir.existsSync()) {
      dir.createSync(recursive: true);
      print('Created directory: $path');
    }

    for (final file in files) {
      final filePath = '$path/$file';
      final f = File(filePath);
      if (!f.existsSync()) {
        f.writeAsStringSync('// $file');
        print('Created file: $filePath');
      }
    }
  });

  print('\n✅ Project structure created successfully!');
}
