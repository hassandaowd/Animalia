import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lottie/lottie.dart';
import 'package:flip_card/flip_card.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../bloc/animals_bloc.dart';
import '../widgets/sound_meter.dart';
import '../widgets/mouth_icon.dart';
import '../../domain/entities/animal.dart';
import 'animal_detail_page.dart';

class AnimalsListPage extends StatefulWidget {
  const AnimalsListPage({super.key});

  @override
  State<AnimalsListPage> createState() => _AnimalsListPageState();
}

class _AnimalsListPageState extends State<AnimalsListPage> {
  TtsLang _selectedLang = TtsLang.auto;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffFCEFD4),
      appBar: AppBar(
        title: const Text('الحيوانات • Animals', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: const Color(0xffFFB84C),
        toolbarHeight: 88,
      ),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 8),
            _buildToggleRow(),
            BlocBuilder<AnimalsBloc, AnimalsState>(
              builder: (context, state) {
                if (state is AnimalsLoading) {
                  return const Expanded(child: Center(child: CircularProgressIndicator()));
                } else if (state is AnimalsError) {
                  return Expanded(child: Center(child: Text('Error: ${state.message}')));
                } else if (state is AnimalsLoaded) {
                  return Expanded(
                    child: Column(
                      children: [
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 300),
                          child: state.isSpeaking
                              ? Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const SizedBox(width: 8),
                              MouthIcon(speaking: true),
                              const SizedBox(width: 12),
                              const Text('Listening...', style: TextStyle(fontWeight: FontWeight.bold)),
                              const SizedBox(width: 12),
                              SoundMeter(playing: true, width: 140, height: 32, bars: 5),
                              const SizedBox(width: 8),
                              SizedBox(height: 80),
                            ],
                          )
                              : const SizedBox(height: 20),
                        ),
                        Expanded(
                          child: GridView.builder(
                            padding: const EdgeInsets.all(12),
                            physics: const BouncingScrollPhysics(),
                            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              childAspectRatio: 0.65,
                              crossAxisSpacing: 12,
                              mainAxisSpacing: 12,
                            ),
                            itemCount: state.animals.length,
                            itemBuilder: (context, index) {
                              final animal = state.animals[index];
                              final isSpeaking = state.speakingAnimalId == animal.id && state.isSpeaking;
                              return _buildCard(context, animal, isSpeaking);
                            },
                          ),
                        ),
                      ],
                    ),
                  );
                } else {
                  return const Expanded(child: SizedBox.shrink());
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildToggleRow() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 12),
      child: Row(
        children: [
          ToggleButtons(
            borderRadius: BorderRadius.circular(12),
            isSelected: [
              _selectedLang == TtsLang.en,
              _selectedLang == TtsLang.ar,
              _selectedLang == TtsLang.auto,
            ],
            onPressed: (index) {
              setState(() {
                _selectedLang = TtsLang.values[index];
              });
            },
            children: const [
              Padding(padding: EdgeInsets.symmetric(horizontal: 12), child: Text('English')),
              Padding(padding: EdgeInsets.symmetric(horizontal: 12), child: Text('Arabic')),
              Padding(padding: EdgeInsets.symmetric(horizontal: 12), child: Text('Auto')),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: ElevatedButton.icon(
              onPressed: () {
                // optional: stop any speaking
                context.read<AnimalsBloc>().add(StopSpeakingEvent());
              },
              icon: const Icon(Icons.stop),
              label: const Text('Stop'),
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFFFB199)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCard(BuildContext context, Animal animal, bool isSpeaking) {
    return FlipCard(
      direction: FlipDirection.HORIZONTAL,
      front: GestureDetector(
        onTap: () => _onTapAnimal(context, animal),
        onLongPress: ()=>_onLongTapAnimal(context, animal),
        child: Card(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          elevation: 6,
          child: Column(
            children: [
              Expanded(
                child: Hero(
                  tag: 'animal-image-${animal.id}',
                  child: ClipRRect(
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
                    child: CachedNetworkImage(
                      imageUrl: animal.imageUrl,
                      fit: BoxFit.cover,
                      width: double.infinity,
                      placeholder: (c, u) => Container(
                        color: Colors.grey[100],
                        child: const Center(child: CircularProgressIndicator()),
                      ),
                      errorWidget: (c, u, e) => Container(
                        color: Colors.grey[100],
                        child: const Icon(Icons.broken_image, size: 48),
                      ),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
                child: Column(
                  children: [
                    Text(animal.nameEn, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 6),
                    Text(animal.nameAr, style: const TextStyle(fontSize: 14, color: Colors.black54)),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Container(
                            // height: 40,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(colors: [Color(0xFF6DD3F8), Color(0xFF7EE7C7)]),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
                            child: FittedBox(fit:BoxFit.scaleDown,child: Text(animal.soundNameEn, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),overflow: TextOverflow.ellipsis,)),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Container(
                            // height: 40,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(colors: [Color(0xFF6DD3F8), Color(0xFF7EE7C7)]),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
                            child: FittedBox(fit: BoxFit.scaleDown,child: Text(animal.soundNameAr, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),overflow: TextOverflow.ellipsis,)),
                          ),
                        ),
                        // const SizedBox(width: 8),

                        // if (isSpeaking) const Padding(padding: EdgeInsets.only(left: 6), child: Icon(Icons.volume_up, color: Colors.redAccent)),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      back: Container(
        decoration: BoxDecoration(
          color: Colors.orange.shade200,
          borderRadius: BorderRadius.circular(18),
        ),
        alignment: Alignment.center,
        child: Text('${animal.nameEn}\n${animal.nameAr}',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
      ),
    );
  }

  void _onTapAnimal(BuildContext context, Animal animal) {
    final lang = _selectedLang;
    // dispatch speak event
    // context.read<AnimalsBloc>().add(SpeakAnimalEvent(animal: animal, lang: lang));
    // navigate to detail page with autoplay and preloaded audio
    Navigator.push(context, MaterialPageRoute(builder: (_) => AnimalDetailPage(animal: animal, ttsLang: lang)));
  }

  void _onLongTapAnimal(BuildContext context, Animal animal) {
    final lang = _selectedLang;
    // dispatch speak event
    context.read<AnimalsBloc>().add(SpeakAnimalEvent(animal: animal, lang: lang));
    // navigate to detail page with autoplay and preloaded audio

  }
}