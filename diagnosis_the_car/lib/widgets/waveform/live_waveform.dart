import 'dart:math';
import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

class LiveWaveform extends StatefulWidget {
  const LiveWaveform({
    super.key,
    this.barCount   = 28,
    this.height     = 80,
    this.isAnimating = true,
    this.amplitudes,           // pass real mic amplitudes when available
  });

  final int           barCount;
  final double        height;
  final bool          isAnimating;
  final List<double>? amplitudes; // values 0.0 – 1.0

  @override
  State<LiveWaveform> createState() => _LiveWaveformState();
}

class _LiveWaveformState extends State<LiveWaveform>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  final _random = Random();
  late List<double> _heights;

  @override
  void initState() {
    super.initState();
    _heights = List.generate(widget.barCount, (_) => _random.nextDouble());

    _controller = AnimationController(
      vsync:    this,
      duration: const Duration(milliseconds: 200),
    )..addListener(_updateBars);

    if (widget.isAnimating) _controller.repeat();
  }

  void _updateBars() {
    if (!mounted) return;
    setState(() {
      _heights = List.generate(
        widget.barCount,
        (i) => 0.15 + _random.nextDouble() * 0.85,
      );
    });
  }

  @override
  void didUpdateWidget(LiveWaveform old) {
    super.didUpdateWidget(old);
    if (widget.isAnimating && !_controller.isAnimating) {
      _controller.repeat();
    } else if (!widget.isAnimating && _controller.isAnimating) {
      _controller.stop();
    }

    // Use real amplitudes if provided
    if (widget.amplitudes != null) {
      _heights = widget.amplitudes!;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final barWidth = 3.0;
    final gap      = 2.5;

    return SizedBox(
      height: widget.height,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: List.generate(widget.barCount, (i) {
          final h = (_heights[i] * widget.height).clamp(4.0, widget.height);
          return Padding(
            padding: EdgeInsets.symmetric(horizontal: gap / 2),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              curve:    Curves.easeInOut,
              width:    barWidth,
              height:   h,
              decoration: BoxDecoration(
                color:        AppColors.waveformActive,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          );
        }),
      ),
    );
  }
}
