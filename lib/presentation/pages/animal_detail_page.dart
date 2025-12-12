import 'dart:async';
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lottie/lottie.dart';

import '../../domain/entities/animal.dart';
import '../widgets/sound_meter.dart';
import '../bloc/animals_bloc.dart';

class AnimalDetailPage extends StatefulWidget {
  final Animal animal;
  final TtsLang ttsLang;
  const AnimalDetailPage({super.key, required this.animal, this.ttsLang = TtsLang.auto});

  @override
  State<AnimalDetailPage> createState() => _AnimalDetailPageState();
}

class _AnimalDetailPageState extends State<AnimalDetailPage> {
  late final AudioPlayer _player;
  bool _isPlaying = false;
  bool _preloaded = false;
  Duration _duration = Duration.zero;
  Duration _position = Duration.zero;
  StreamSubscription? _stateSub;
  StreamSubscription? _posSub;
  StreamSubscription? _durSub;

  @override
  void initState() {
    super.initState();
    _player = AudioPlayer();
    _stateSub = _player.onPlayerStateChanged.listen((state) {
      setState(() {
        _isPlaying = state == PlayerState.playing;
      });
    });
    _posSub = _player.onPositionChanged.listen((p) => setState(() => _position = p));
    _durSub = _player.onDurationChanged.listen((d) => setState(() => _duration = d));
    _player.onPlayerComplete.listen((_) {
      setState(() {
        _isPlaying = false;
        _preloaded = false;
        _position = Duration.zero;
      });
    });
    _preloadAndAutoplay();
  }

  Future<void> _preloadAndAutoplay() async {
    try {
      await _player.setSource(UrlSource(widget.animal.soundUrl));
      _preloaded = true;
      // small delay
      await Future.delayed(const Duration(milliseconds: 180));
      await _player.resume();
      // Also ask bloc to speak the name (TTS) concurrently:
      context.read<AnimalsBloc>().add(SpeakAnimalEvent(animal: widget.animal, lang: widget.ttsLang));
    } catch (e) {
      print(e);
      // ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Cannot load sound')));
    }
  }


  Future<void> _togglePlay() async {
    if (!_preloaded) {
      _player.resume();
      _preloadAndAutoplay();
      return;
    }

    if (_isPlaying) {
      await _player.pause();
    } else {
      await _player.resume();
    }
  }

  Future<void> _stop() async {
    await _player.pause();
    setState(() {
      _position = Duration.zero;
    });
    // also stop TTS
    context.read<AnimalsBloc>().add(StopSpeakingEvent());
  }

  @override
  void dispose() {
    _stateSub?.cancel();
    _posSub?.cancel();
    _durSub?.cancel();
    _player.dispose();
    super.dispose();
  }

  String _format(Duration d) {
    final mm = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final ss = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$mm:$ss';
  }

  @override
  Widget build(BuildContext context) {
    final animal = widget.animal;
    return Scaffold(
      appBar: AppBar(
        title: Text('${animal.nameEn} • ${animal.nameAr}'),
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.black87,
        elevation: 0,
      ),
      body: Column(
        children: [
          Expanded(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(18.0),
                child: Hero(
                  tag: 'animal-image-${animal.id}',
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(24),
                    child: CachedNetworkImage(
                      imageUrl: animal.imageUrl,
                      width: double.infinity,
                      height: double.infinity,
                      fit: BoxFit.contain,
                      placeholder: (c, u) => Container(color: Colors.grey[100], child: const Center(child: CircularProgressIndicator())),
                      errorWidget: (c, u, e) => Container(color: Colors.grey[100], child: const Icon(Icons.broken_image, size: 80)),
                    ),
                  ),
                ),
              ),
            ),
          ),
          Container(
            width: double.infinity,
            decoration: const BoxDecoration(
              color: Color(0xFFCFF7EE),
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(animal.soundNameEn, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                Text(animal.soundNameAr, style: const TextStyle(fontSize: 20, color: Colors.black54)),
                const SizedBox(height: 12),
                // Lottie speaking visual
                if (_isPlaying)
                  SizedBox(height: 64, child: Lottie.asset('assets/lottie/speaking.json', repeat: true))
                else
                  const SizedBox(height: 64),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ElevatedButton(
                      onPressed: _togglePlay,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF7EE7C7),
                        shape: const CircleBorder(),
                        padding: const EdgeInsets.all(14),
                        elevation: 6,
                      ),
                      child: Icon(_isPlaying ? Icons.pause : Icons.play_arrow, size: 32, color: Colors.white),
                    ),
                    const SizedBox(width: 16),
                    ElevatedButton(
                      onPressed: _stop,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFFB199),
                        shape: const StadiumBorder(),
                        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                      ),
                      child: const Text('Stop', style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                    const SizedBox(width: 18),
                    SoundMeter(playing: _isPlaying, width: 120, height: 34, bars: 5),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Text(_format(_position)),
                    Expanded(
                      child: Slider(
                        min: 0,
                        max: _duration.inMilliseconds.toDouble().clamp(1.0, double.infinity),
                        value: _position.inMilliseconds.toDouble().clamp(0.0, _duration.inMilliseconds.toDouble().clamp(1.0, double.infinity)),
                        onChanged: (value) async {
                          final pos = Duration(milliseconds: value.toInt());
                          await _player.seek(pos);
                        },
                      ),
                    ),
                    Text(_format(_duration)),
                  ],
                ),
              ],
            ),
          )
        ],
      ),
    );
  }
}