import 'package:flutter/material.dart';

class MouthIcon extends StatefulWidget {
  final bool speaking;
  final double size;
  const MouthIcon({super.key, required this.speaking, this.size = 56});

  @override
  State<MouthIcon> createState() => _MouthIconState();
}

class _MouthIconState extends State<MouthIcon> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 400));
    if (widget.speaking) _ctrl.repeat(reverse: true);
  }

  @override
  void didUpdateWidget(covariant MouthIcon oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.speaking) {
      _ctrl.repeat(reverse: true);
    } else {
      _ctrl.stop();
      _ctrl.value = 0.0;
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (context, child) {
        final open = widget.speaking ? (0.6 + 0.4 * _ctrl.value) : 0.0;
        return SizedBox(
          width: widget.size,
          height: widget.size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // face circle
              Container(
                width: widget.size,
                height: widget.size,
                decoration: BoxDecoration(
                  color: Colors.orangeAccent,
                  shape: BoxShape.circle,
                ),
              ),
              // mouth
              Positioned(
                bottom: widget.size * 0.22,
                child: Container(
                  width: widget.size * 0.6,
                  height: widget.size * (0.12 + open * 0.25),
                  decoration: BoxDecoration(
                    color: Colors.black,
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              // eyes
              Positioned(
                top: widget.size * 0.22,
                left: widget.size * 0.25,
                child: Container(
                  width: widget.size * 0.11,
                  height: widget.size * 0.11,
                  decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                ),
              ),
              Positioned(
                top: widget.size * 0.22,
                right: widget.size * 0.25,
                child: Container(
                  width: widget.size * 0.11,
                  height: widget.size * 0.11,
                  decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}