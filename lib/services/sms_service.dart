import 'package:url_launcher/url_launcher.dart';
import 'package:geolocator/geolocator.dart';
import '../models/contact.dart';

class SmsService {
  static Future<void> sendSosAlert({
    required List<Contact> contacts,
    required Position location,
    required String senderName,
  }) async {
    final mapsLink =
        'https://maps.google.com/?q=${location.latitude},${location.longitude}';

    final message = '🚨 EMERGENCY ALERT from $senderName. '
        'I am in an unsafe situation. '
        'My location: $mapsLink '
        'Please call me immediately. Sent via Trinetra.';

    final phones = contacts.map((c) => c.phone).join(',');
    final encoded = Uri.encodeComponent(message);
    final uri = Uri.parse('sms:$phones?body=$encoded');

    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  static Future<void> sendLocationUpdate({
    required List<Contact> contacts,
    required Position location,
    required String senderName,
  }) async {
    final mapsLink =
        'https://maps.google.com/?q=${location.latitude},${location.longitude}';
    final message = '📍 Update from $senderName. Still needs help. Location: $mapsLink';
    final phones = contacts.map((c) => c.phone).join(',');
    final encoded = Uri.encodeComponent(message);
    final uri = Uri.parse('sms:$phones?body=$encoded');
    if (await canLaunchUrl(uri)) await launchUrl(uri);
  }

  static Future<void> sendSafeMessage({
    required List<Contact> contacts,
    required String senderName,
  }) async {
    const message = '✅ I am safe now. Thank you. — Trinetra';
    final phones = contacts.map((c) => c.phone).join(',');
    final encoded = Uri.encodeComponent(message);
    final uri = Uri.parse('sms:$phones?body=$encoded');
    if (await canLaunchUrl(uri)) await launchUrl(uri);
  }
}