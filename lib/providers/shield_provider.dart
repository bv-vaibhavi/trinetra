import 'dart:async';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/contact.dart';
import '../models/incident.dart';
import '../services/storage_service.dart';
import '../services/location_service.dart';
import '../services/sms_service.dart';

enum ShieldStatus { inactive, active, sos }

class ShieldProvider extends ChangeNotifier {
  ShieldStatus _status = ShieldStatus.inactive;
  List<Contact> _contacts = [];
  List<Incident> _incidents = [];
  String _userName = 'User';
  String _fakeCallerName = 'Dad';
  bool _isLoading = false;
  Timer? _locationUpdateTimer;
  Position? _lastKnownPosition;

  ShieldStatus get status => _status;
  List<Contact> get contacts => _contacts;
  List<Incident> get incidents => _incidents;
  String get userName => _userName;
  String get fakeCallerName => _fakeCallerName;
  bool get isLoading => _isLoading;
  bool get isShieldActive => _status != ShieldStatus.inactive;

  Future<void> init() async {
    _isLoading = true;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    _userName = prefs.getString('user_name') ?? 'User';
    _fakeCallerName = prefs.getString('fake_caller_name') ?? 'Dad';

    _contacts = await StorageService.getContacts();
    _incidents = await StorageService.getIncidents();

    _isLoading = false;
    notifyListeners();
  }

  void toggleShield() {
    if (_status == ShieldStatus.inactive) {
      _status = ShieldStatus.active;
    } else if (_status == ShieldStatus.active) {
      _status = ShieldStatus.inactive;
      _locationUpdateTimer?.cancel();
    }
    notifyListeners();
  }

  Future<void> triggerSOS(BuildContext context) async {
    _status = ShieldStatus.sos;
    notifyListeners();

    // Get location
    final position = await LocationService.getCurrentLocation();
    _lastKnownPosition = position;

    if (position != null && _contacts.isNotEmpty) {
      // Send initial SOS SMS
      await SmsService.sendSosAlert(
        contacts: _contacts,
        location: position,
        senderName: _userName,
      );

      // Save incident to DB
      final incident = Incident(
        triggeredAt: DateTime.now(),
        latitude: position.latitude.toString(),
        longitude: position.longitude.toString(),
        locationAddress: LocationService.formatLocation(position),
      );
      await StorageService.saveIncident(incident);
      _incidents = await StorageService.getIncidents();

      // Send location update every 2 minutes
      _locationUpdateTimer = Timer.periodic(
        const Duration(minutes: 2),
        (_) => _sendLocationUpdate(),
      );
    }

    notifyListeners();
  }

  Future<void> _sendLocationUpdate() async {
    final position = await LocationService.getCurrentLocation();
    if (position != null && _contacts.isNotEmpty) {
      await SmsService.sendLocationUpdate(
        contacts: _contacts,
        location: position,
        senderName: _userName,
      );
    }
  }

  Future<void> cancelSOS() async {
    _locationUpdateTimer?.cancel();
    _status = ShieldStatus.inactive;

    if (_contacts.isNotEmpty) {
      await SmsService.sendSafeMessage(
        contacts: _contacts,
        senderName: _userName,
      );
    }
    notifyListeners();
  }

  Future<void> saveContact(Contact contact) async {
    await StorageService.saveContact(contact);
    _contacts = await StorageService.getContacts();
    notifyListeners();
  }

  Future<void> deleteContact(int id) async {
    await StorageService.deleteContact(id);
    _contacts = await StorageService.getContacts();
    notifyListeners();
  }

  Future<void> saveSettings({String? name, String? callerName}) async {
    final prefs = await SharedPreferences.getInstance();
    if (name != null) {
      _userName = name;
      await prefs.setString('user_name', name);
    }
    if (callerName != null) {
      _fakeCallerName = callerName;
      await prefs.setString('fake_caller_name', callerName);
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _locationUpdateTimer?.cancel();
    super.dispose();
  }
}
