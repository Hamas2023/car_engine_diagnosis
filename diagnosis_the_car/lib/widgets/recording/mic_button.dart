import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

class MicButton extends StatefulWidget {
  const MicButton({super.key, required this.onTap, this.size = 88});
  final VoidCallback onTap;
  final double       size;

  @override
  State<MicButton> createState() => _MicButtonState();
}

class _MicButtonState extends State<MicButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulse;
  late Animation<double>   _scale;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync:    this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);
    _scale = Tween<double>(begin: 1.0, end: 1.10).animate(
      CurvedAnimation(parent: _pulse, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      child: AnimatedBuilder(
        animation: _scale,
        builder: (_, child) => Transform.scale(scale: _scale.value, child: child),
        child: Container(
          width:  widget.size,
          height: widget.size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.primary, width: 2.5),
            // Outer glow ring
            boxShadow: [
              BoxShadow(
                color:        AppColors.primary.withValues(alpha: 0.25),
                blurRadius:   20,
                spreadRadius: 4,
              ),
            ],
            color: AppColors.primarySurface,
          ),
          child: Icon(
            Icons.mic,
            color: AppColors.primaryLight,
            size:  widget.size * 0.42,
          ),
        ),
      ),
    );
  }
}
