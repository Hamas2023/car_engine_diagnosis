import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

class StopButton extends StatefulWidget {
  const StopButton({super.key, required this.onTap, this.size = 80});
  final VoidCallback onTap;
  final double       size;

  @override
  State<StopButton> createState() => _StopButtonState();
}

class _StopButtonState extends State<StopButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _blink;
  late Animation<double>   _opacity;

  @override
  void initState() {
    super.initState();
    _blink = AnimationController(
      vsync:    this,
      duration: const Duration(milliseconds: 800),
    )..repeat(reverse: true);
    _opacity = Tween<double>(begin: 0.6, end: 1.0).animate(_blink);
  }

  @override
  void dispose() {
    _blink.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      child: Container(
        width:  widget.size,
        height: widget.size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.recordRed, width: 2),
          color: Colors.transparent,
        ),
        child: Center(
          child: FadeTransition(
            opacity: _opacity,
            child: Container(
              width:  widget.size * 0.36,
              height: widget.size * 0.36,
              decoration: BoxDecoration(
                color:        AppColors.recordRed,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
