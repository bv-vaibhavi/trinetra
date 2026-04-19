import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/shield_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/shield_button.dart';
import 'fake_call_screen.dart';
import 'incident_log_screen.dart';
import 'setup_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ShieldProvider>(
      builder: (context, shield, _) {
        return Scaffold(
          backgroundColor: AppTheme.background,
          appBar: AppBar(
            title: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.shield, color: AppTheme.primary, size: 20),
                SizedBox(width: 8),
                Text('Trinetra'),
              ],
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.history_rounded),
                onPressed: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const IncidentLogScreen())),
              ),
              IconButton(
                icon: const Icon(Icons.settings_rounded),
                onPressed: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const SetupScreen())),
              ),
            ],
          ),
          body: SafeArea(
            child: Column(
              children: [
                // Status bar
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  color: shield.status == ShieldStatus.sos
                      ? AppTheme.primary.withOpacity(0.15)
                      : shield.isShieldActive
                          ? AppTheme.success.withOpacity(0.1)
                          : AppTheme.surface,
                  child: Center(
                    child: Text(
                      shield.status == ShieldStatus.sos
                          ? '🚨  SOS ACTIVE — Alerting contacts'
                          : shield.isShieldActive
                              ? '🛡️  Shield Active — You are protected'
                              : '○  Shield Inactive',
                      style: TextStyle(
                        color: shield.status == ShieldStatus.sos
                            ? AppTheme.primary
                            : shield.isShieldActive
                                ? AppTheme.success
                                : AppTheme.textSecondary,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ),

                const Spacer(),

                // Main shield button
                ShieldButton(
                  isActive: shield.isShieldActive,
                  isSOS: shield.status == ShieldStatus.sos,
                  onTap: () {
                    if (shield.contacts.isEmpty) {
                      _showNoContactsDialog(context);
                      return;
                    }
                    shield.toggleShield();
                  },
                ),

                const SizedBox(height: 24),

                Text(
                  shield.status == ShieldStatus.sos
                      ? 'SOS Triggered'
                      : shield.isShieldActive
                          ? 'Tap to deactivate'
                          : 'Tap to activate shield',
                  style: TextStyle(
                    color: shield.isShieldActive
                        ? AppTheme.textPrimary
                        : AppTheme.textSecondary,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),

                const Spacer(),

                // Action buttons row
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Row(
                    children: [
                      // Fake Call button
                      Expanded(
                        child: _ActionCard(
                          icon: Icons.call_rounded,
                          label: 'Fake Call',
                          subtitle: shield.fakeCallerName,
                          color: const Color(0xFF1E88E5),
                          onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => FakeCallScreen(
                                      callerName: shield.fakeCallerName))),
                        ),
                      ),
                      const SizedBox(width: 12),
                      // SOS button
                      Expanded(
                        child: _ActionCard(
                          icon: Icons.emergency_rounded,
                          label: 'SOS Now',
                          subtitle: '${shield.contacts.length} contacts',
                          color: AppTheme.primary,
                          onTap: () async {
                            if (shield.contacts.isEmpty) {
                              _showNoContactsDialog(context);
                              return;
                            }
                            _showSosConfirm(context, shield);
                          },
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Cancel SOS button (only visible during SOS)
                if (shield.status == ShieldStatus.sos)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () => _showCancelConfirm(context, shield),
                        icon: const Icon(Icons.check_circle_outline),
                        label: const Text('I am safe — Cancel SOS'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppTheme.success,
                          side: const BorderSide(color: AppTheme.success),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                    ),
                  ),

                const SizedBox(height: 32),

                // Contacts summary
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.people_outline,
                          size: 14, color: AppTheme.textSecondary),
                      const SizedBox(width: 6),
                      Text(
                        shield.contacts.isEmpty
                            ? 'No emergency contacts set'
                            : '${shield.contacts.length} emergency contact${shield.contacts.length > 1 ? 's' : ''} ready',
                        style: const TextStyle(
                            color: AppTheme.textSecondary, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showNoContactsDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppTheme.surface,
        title: const Text('No Contacts Set',
            style: TextStyle(color: AppTheme.textPrimary)),
        content: const Text(
            'Please add at least one emergency contact before activating the shield.',
            style: TextStyle(color: AppTheme.textSecondary)),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const SetupScreen()));
            },
            child:
                const Text('Add Contact', style: TextStyle(color: AppTheme.primary)),
          ),
        ],
      ),
    );
  }

  void _showSosConfirm(BuildContext context, ShieldProvider shield) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppTheme.surface,
        title: const Text('Trigger SOS?',
            style: TextStyle(color: AppTheme.primary, fontWeight: FontWeight.bold)),
        content: Text(
            'This will immediately send your live location to ${shield.contacts.length} emergency contact(s) via SMS.',
            style: const TextStyle(color: AppTheme.textSecondary)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel',
                style: TextStyle(color: AppTheme.textSecondary)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              shield.triggerSOS(context);
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primary),
            child: const Text('SEND SOS'),
          ),
        ],
      ),
    );
  }

  void _showCancelConfirm(BuildContext context, ShieldProvider shield) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppTheme.surface,
        title: const Text('Are you safe?',
            style: TextStyle(color: AppTheme.textPrimary)),
        content: const Text(
            'This will notify your emergency contacts that you are safe and cancel the SOS.',
            style: TextStyle(color: AppTheme.textSecondary)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Back',
                style: TextStyle(color: AppTheme.textSecondary)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              shield.cancelSOS();
            },
            style:
                ElevatedButton.styleFrom(backgroundColor: AppTheme.success),
            child: const Text('Yes, I am safe'),
          ),
        ],
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const _ActionCard({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.4)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 8),
            Text(label,
                style: TextStyle(
                    color: color, fontWeight: FontWeight.bold, fontSize: 14)),
            const SizedBox(height: 2),
            Text(subtitle,
                style:
                    const TextStyle(color: AppTheme.textSecondary, fontSize: 11)),
          ],
        ),
      ),
    );
  }
}
