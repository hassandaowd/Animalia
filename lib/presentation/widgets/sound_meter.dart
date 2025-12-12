import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';

class SoundMeter extends StatefulWidget {
  final bool playing;
  final double width;
  final double height;
  final int bars;
  const SoundMeter({super.key, required this.playing, this.width = 120, this.height = 36, this.bars = 5});

  @override
  State<SoundMeter> createState() => _SoundMeterState();
}

class _SoundMeterState extends State<SoundMeter> {
  late Timer _timer;
  final _rand = Random();
  late List<double> _heights;

  @override
  void initState() {
    super.initState();
    _heights = List<double>.filled(widget.bars, widget.height * 0.25);
    _timer = Timer.periodic(const Duration(milliseconds: 130), (_) {
      if (mounted) {
        setState(() {
          if (widget.playing) {
            _heights = List.generate(widget.bars, (_) => (0.2 + _rand.nextDouble() * 0.8) * widget.height);
          } else {
            _heights = List<double>.filled(widget.bars, widget.height * 0.18);
          }
        });
      }
    });
  }

  @override
  void didUpdateWidget(covariant SoundMeter oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.playing) {
      setState(() {
        _heights = List<double>.filled(widget.bars, widget.height * 0.18);
      });
    }
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final barWidth = (widget.width - (widget.bars - 1) * 6) / widget.bars;
    return SizedBox(
      width: widget.width,
      height: widget.height,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: List.generate(widget.bars, (i) {
          return AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            width: barWidth,
            height: _heights[i],
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(6),
              boxShadow: const [BoxShadow(blurRadius: 6, color: Colors.black26, offset: Offset(0,2))],
            ),
          );
        }),
      ),
    );
  }
}