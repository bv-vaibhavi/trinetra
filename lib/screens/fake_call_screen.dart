import 'dart:async';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class FakeCallScreen extends StatefulWidget {
  final String callerName;
  const FakeCallScreen({super.key, required this.callerName});

  @override
  State<FakeCallScreen> createState() => _FakeCallScreenState();
}

class _FakeCallScreenState extends State<FakeCallScreen> {
  int _seconds = 0;
  Timer? _timer;
  bool _answered = false;

  @override
  void initState() {
    super.initState();
    // Auto-ring for 3 seconds then show answered state
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) setState(() => _answered = true);
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (mounted) setState(() => _seconds++);
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String get _callDuration {
    final m = _seconds ~/ 60;
    final s = _seconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1C1C1E),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 60),

            // Caller name
            Text(
              widget.callerName,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 36,
                fontWeight: FontWeight.w300,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _answered ? _callDuration : 'Incoming call...',
              style: const TextStyle(color: Colors.white60, fontSize: 16),
            ),

            const SizedBox(height: 40),

            // Avatar
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.grey.shade800,
              ),
              child: Center(
                child: Text(
                  widget.callerName.isNotEmpty
                      ? widget.callerName[0].toUpperCase()
                      : '?',
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 52,
                      fontWeight: FontWeight.w400),
                ),
              ),
            ),

            const Spacer(),

            if (!_answered) ...[
              // Incoming call buttons
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _CallButton(
                    icon: Icons.call_end,
                    color: AppTheme.primary,
                    label: 'Decline',
                    onTap: () => Navigator.pop(context),
                  ),
                  _CallButton(
                    icon: Icons.call,
                    color: AppTheme.success,
                    label: 'Answer',
                    onTap: () => setState(() => _answered = true),
                  ),
                ],
              ),
            ] else ...[
              // Active call buttons
              const Wrap(
                spacing: 24,
                runSpacing: 24,
                alignment: WrapAlignment.center,
                children: [
                  _SmallCallButton(icon: Icons.mic_off, label: 'Mute'),
                  _SmallCallButton(icon: Icons.dialpad, label: 'Keypad'),
                  _SmallCallButton(icon: Icons.volume_up, label: 'Speaker'),
                  _SmallCallButton(icon: Icons.add_call, label: 'Add'),
                ],
              ),
              const SizedBox(height: 40),
              _CallButton(
                icon: Icons.call_end,
                color: AppTheme.primary,
                label: 'End',
                onTap: () => Navigator.pop(context),
              ),
            ],

            const SizedBox(height: 60),
          ],
        ),
      ),
    );
  }
}

class _CallButton extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final VoidCallback onTap;

  const _CallButton({
    required this.icon,
    required this.color,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          CircleAvatar(
              radius: 36,
              backgroundColor: color,
              child: Icon(icon, color: Colors.white, size: 32)),
          const SizedBox(height: 8),
          Text(label,
              style: const TextStyle(color: Colors.white70, fontSize: 13)),
        ],
      ),
    );
  }
}

class _SmallCallButton extends StatelessWidget {
  final IconData icon;
  final String label;

  const _SmallCallButton({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        CircleAvatar(
            radius: 28,
            backgroundColor: Colors.white12,
            child: Icon(icon, color: Colors.white, size: 22)),
        const SizedBox(height: 6),
        Text(label,
            style: const TextStyle(color: Colors.white54, fontSize: 11)),
      ],
    );
  }
}
