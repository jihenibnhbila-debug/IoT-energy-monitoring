import 'package:firebase_database/firebase_database.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/energy_data.dart';
import '../models/site.dart';

class FirebaseService {
  final DatabaseReference _dbRef = FirebaseDatabase.instance.ref();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Stream des données en temps réel depuis Realtime Database
  Stream<EnergyData> getRealtimeEnergy(String siteId) {
    return _dbRef.child('sites/$siteId/current').onValue.map((event) {
      final data = event.snapshot.value as Map<dynamic, dynamic>;
      return EnergyData.fromMap(data);
    });
  }

  // Récupération de l'historique depuis Firestore
  Future<List<EnergyData>> getHistory(String siteId, DateTime start, DateTime end) async {
    final snapshot = await _firestore
        .collection('sites')
        .doc(siteId)
        .collection('history')
        .where('timestamp', isGreaterThanOrEqualTo: start.millisecondsSinceEpoch)
        .where('timestamp', isLessThanOrEqualTo: end.millisecondsSinceEpoch)
        .orderBy('timestamp', descending: true)
        .get();

    return snapshot.docs.map((doc) => EnergyData.fromMap(doc.data())).toList();
  }

  // Contrôle des relais (Mode Eco)
  Future<void> updateRelayStatus(String siteId, bool status) async {
    await _dbRef.child('sites/$siteId/relay').set(status);
  }
}
