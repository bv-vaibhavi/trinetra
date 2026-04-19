import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class ShieldButton extends StatefulWidget {
  final bool isActive;
  final bool isSOS;
  final VoidCallback onTap;

  const ShieldButton({
    super.key,
    required this.isActive,
    required this.isSOS,
    required this.onTap,
  });

  @override
  State<ShieldButton> createState() => _ShieldButtonState();
}

class _ShieldButtonState extends State<ShieldButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.12).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.isSOS
        ? AppTheme.primary
        : widget.isActive
            ? AppTheme.success
            : AppTheme.surfaceElevated;

    final icon = widget.isSOS
        ? Icons.warning_rounded
        : widget.isActive
            ? Icons.shield
            : Icons.shield_outlined;

    return GestureDetector(
      onTap: widget.onTap,
      child: AnimatedBuilder(
        animation: _pulseAnimation,
        builder: (context, child) {
          final scale =
              (widget.isActive || widget.isSOS) ? _pulseAnimation.value : 1.0;
          return Transform.scale(
            scale: scale,
            child: Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: color.withOpacity(0.15),
                border: Border.all(color: color, width: 3),
                boxShadow: (widget.isActive || widget.isSOS)
                    ? [
                        BoxShadow(
                          color: color.withOpacity(0.4),
                          blurRadius: 40,
                          spreadRadius: 10,
                        )
                      ]
                    : [],
              ),
              child: Icon(icon, size: 90, color: color),
            ),
          );
        },
      ),
    );
  }
}
