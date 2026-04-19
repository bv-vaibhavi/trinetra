import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/contact.dart';
import '../providers/shield_provider.dart';
import '../theme/app_theme.dart';

class SetupScreen extends StatefulWidget {
  const SetupScreen({super.key});

  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> {
  final _nameController = TextEditingController();
  final _callerController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final shield = context.read<ShieldProvider>();
    _nameController.text = shield.userName;
    _callerController.text = shield.fakeCallerName;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _callerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Setup')),
      body: Consumer<ShieldProvider>(
        builder: (context, shield, _) {
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              // Personal info section
              const _SectionHeader(title: 'Your Information'),
              const SizedBox(height: 12),
              TextField(
                controller: _nameController,
                style: const TextStyle(color: AppTheme.textPrimary),
                decoration: const InputDecoration(
                  labelText: 'Your Name',
                  hintText: 'Used in SOS message',
                  prefixIcon: Icon(Icons.person_outline, color: AppTheme.textSecondary),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _callerController,
                style: const TextStyle(color: AppTheme.textPrimary),
                decoration: const InputDecoration(
                  labelText: 'Fake Caller Name',
                  hintText: 'e.g. Dad, Mom, Priya',
                  prefixIcon: Icon(Icons.call_outlined, color: AppTheme.textSecondary),
                ),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () {
                  shield.saveSettings(
                    name: _nameController.text.trim(),
                    callerName: _callerController.text.trim(),
                  );
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Settings saved'),
                      backgroundColor: AppTheme.success,
                    ),
                  );
                },
                child: const Text('Save Settings'),
              ),

              const SizedBox(height: 32),

              // Emergency contacts section
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const _SectionHeader(title: 'Emergency Contacts'),
                  TextButton.icon(
                    onPressed: shield.contacts.length >= 3
                        ? null
                        : () => _showAddContactDialog(context, shield),
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('Add'),
                    style: TextButton.styleFrom(foregroundColor: AppTheme.primary),
                  ),
                ],
              ),

              if (shield.contacts.isEmpty)
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: AppTheme.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppTheme.divider),
                  ),
                  child: const Column(
                    children: [
                      Icon(Icons.person_add_outlined,
                          size: 40, color: AppTheme.textSecondary),
                      SizedBox(height: 12),
                      Text('No emergency contacts yet',
                          style: TextStyle(color: AppTheme.textSecondary)),
                      SizedBox(height: 4),
                      Text('Add up to 3 contacts who will receive your SOS',
                          style: TextStyle(
                              color: AppTheme.textSecondary, fontSize: 12),
                          textAlign: TextAlign.center),
                    ],
                  ),
                )
              else
                ...shield.contacts.asMap().entries.map((entry) {
                  final contact = entry.value;
                  return _ContactTile(
                    contact: contact,
                    onDelete: () => shield.deleteContact(contact.id!),
                  );
                }),

              const SizedBox(height: 32),

              // Trigger instructions
              const _SectionHeader(title: 'How to Trigger SOS'),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppTheme.divider),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _TriggerStep(
                        step: '1',
                        text: 'Activate shield from the home screen'),
                    SizedBox(height: 12),
                    _TriggerStep(
                        step: '2',
                        text:
                            'Press Vol Up → Vol Down → Vol Up within 2 seconds (coming in next version)'),
                    SizedBox(height: 12),
                    _TriggerStep(
                        step: '3',
                        text:
                            'Or tap the red SOS button directly from the home screen'),
                    SizedBox(height: 12),
                    _TriggerStep(
                        step: '4',
                        text:
                            'Your location is sent via SMS every 2 minutes until you cancel'),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showAddContactDialog(BuildContext context, ShieldProvider shield) {
    final nameCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppTheme.surface,
        title: const Text('Add Emergency Contact',
            style: TextStyle(color: AppTheme.textPrimary)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              style: const TextStyle(color: AppTheme.textPrimary),
              decoration: const InputDecoration(labelText: 'Name'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: phoneCtrl,
              style: const TextStyle(color: AppTheme.textPrimary),
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                  labelText: 'Phone Number', hintText: '+91XXXXXXXXXX'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel',
                style: TextStyle(color: AppTheme.textSecondary)),
          ),
          ElevatedButton(
            onPressed: () {
              if (nameCtrl.text.trim().isNotEmpty &&
                  phoneCtrl.text.trim().isNotEmpty) {
                shield.saveContact(Contact(
                  name: nameCtrl.text.trim(),
                  phone: phoneCtrl.text.trim(),
                  priority: shield.contacts.length + 1,
                ));
                Navigator.pop(context);
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }
}

class _ContactTile extends StatelessWidget {
  final Contact contact;
  final VoidCallback onDelete;

  const _ContactTile({required this.contact, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.divider),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: AppTheme.primary.withOpacity(0.15),
            child: Text(
              contact.name[0].toUpperCase(),
              style: const TextStyle(
                  color: AppTheme.primary, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(contact.name,
                    style: const TextStyle(
                        color: AppTheme.textPrimary,
                        fontWeight: FontWeight.w600)),
                Text(contact.phone,
                    style: const TextStyle(
                        color: AppTheme.textSecondary, fontSize: 12)),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline,
                color: AppTheme.textSecondary, size: 20),
            onPressed: onDelete,
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(title,
        style: const TextStyle(
            color: AppTheme.textPrimary,
            fontSize: 16,
            fontWeight: FontWeight.bold));
  }
}

class _TriggerStep extends StatelessWidget {
  final String step;
  final String text;

  const _TriggerStep({required this.step, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CircleAvatar(
          radius: 12,
          backgroundColor: AppTheme.primary.withOpacity(0.2),
          child: Text(step,
              style: const TextStyle(
                  color: AppTheme.primary,
                  fontSize: 11,
                  fontWeight: FontWeight.bold)),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(text,
              style: const TextStyle(
                  color: AppTheme.textSecondary, fontSize: 13, height: 1.5)),
        ),
      ],
    );
  }
}
