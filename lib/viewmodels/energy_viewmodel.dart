import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';

import '../models/energy_data.dart';
import '../models/site.dart';

class EnergyViewModel extends ChangeNotifier {
  final DatabaseReference _db = FirebaseDatabase.instance.ref();

  Site? _selectedSite;
  EnergyData? _currentData;
  bool _isEcoMode = false;
  bool _isAutoMode = false;

  Site? get selectedSite => _selectedSite;
  EnergyData? get currentData => _currentData;
  bool get isEcoMode => _isEcoMode;
  bool get isAutoMode => _isAutoMode;

  // 🔥 LOAD CONFIG FROM FIREBASE (IMPORTANT)
  Future<void> loadUserConfig(List<Site> sites) async {
    final snapshot =
    await _db.child("users/user123/config").get();

    if (snapshot.exists) {
      final data = Map<String, dynamic>.from(snapshot.value as Map);

      // 🔥 selected site
      final savedType = data["selectedSite"] ?? "home";

      _selectedSite = sites.firstWhere(
            (s) => s.type.name == savedType,
        orElse: () => sites.first,
      );

      _isEcoMode = data["ecoMode"] ?? false;
      _isAutoMode = data["autoMode"] ?? false;

      notifyListeners();
    }
  }

  // 🔥 UPDATE DATA
  void updateCurrentData(EnergyData data) {
    _currentData = data;

    _db.child("live/user123").set({
      ...data.toMap(),
      "sector": _selectedSite?.type.name ?? "home",
      "time": DateTime.now().toIso8601String(),
    });

    notifyListeners();
  }

  // 🔥 SELECT SITE
  void selectSite(Site site) {
    _selectedSite = site;

    _db.child("users/user123/config").update({
      "selectedSite": site.type.name,
    });

    notifyListeners();
  }

  void toggleEcoMode(bool value) {
    _isEcoMode = value;

    _db.child("users/user123/config").update({
      "ecoMode": value,
    });

    notifyListeners();
  }

  void toggleAutoMode(bool value) {
    _isAutoMode = value;

    _db.child("users/user123/config").update({
      "autoMode": value,
    });

    notifyListeners();
  }
}