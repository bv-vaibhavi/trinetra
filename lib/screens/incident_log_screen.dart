import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../providers/shield_provider.dart';
import '../theme/app_theme.dart';

class IncidentLogScreen extends StatelessWidget {
  const IncidentLogScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Incident Log')),
      body: Consumer<ShieldProvider>(
        builder: (context, shield, _) {
          if (shield.incidents.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.history_toggle_off_rounded,
                      size: 64, color: AppTheme.textSecondary),
                  SizedBox(height: 16),
                  Text('No incidents recorded',
                      style: TextStyle(
                          color: AppTheme.textSecondary, fontSize: 16)),
                  SizedBox(height: 8),
                  Text('Any SOS triggers will appear here',
                      style: TextStyle(
                          color: AppTheme.textSecondary, fontSize: 13)),
                ],
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(20),
            itemCount: shield.incidents.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final incident = shield.incidents[index];
              final formatted = DateFormat('dd MMM yyyy, hh:mm a')
                  .format(incident.triggeredAt);

              return Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                      color: incident.wasCancelled
                          ? AppTheme.divider
                          : AppTheme.primary.withOpacity(0.4)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          incident.wasCancelled
                              ? Icons.check_circle_outline
                              : Icons.warning_rounded,
                          color: incident.wasCancelled
                              ? AppTheme.success
                              : AppTheme.primary,
                          size: 18,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          incident.wasCancelled ? 'Cancelled' : 'SOS Triggered',
                          style: TextStyle(
                            color: incident.wasCancelled
                                ? AppTheme.success
                                : AppTheme.primary,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                        const Spacer(),
                        Text(formatted,
                            style: const TextStyle(
                                color: AppTheme.textSecondary, fontSize: 11)),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        const Icon(Icons.location_on_outlined,
                            size: 14, color: AppTheme.textSecondary),
                        const SizedBox(width: 4),
                        Text(
                          incident.locationAddress,
                          style: const TextStyle(
                              color: AppTheme.textSecondary, fontSize: 12),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
