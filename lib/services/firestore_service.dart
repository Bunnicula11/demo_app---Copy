import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  CollectionReference devicesRef() => _db.collection('devices');

  Future<void> createDevice(Map<String, dynamic> deviceData) async {
    await devicesRef().add({...deviceData, 'createdAt': FieldValue.serverTimestamp()});
  }

  Future<void> updateDevice(String id, Map<String, dynamic> updates) async {
    await devicesRef().doc(id).update(updates);
  }

  Future<void> deleteDevice(String id) async {
    await devicesRef().doc(id).delete();
  }

  Stream<QuerySnapshot> streamUserDevices(String userId) {
    return devicesRef().where('userID', isEqualTo: userId).orderBy('createdAt', descending: true).snapshots();
  }
}
