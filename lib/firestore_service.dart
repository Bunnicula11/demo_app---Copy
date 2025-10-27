import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreService {
  final CollectionReference devices =
      FirebaseFirestore.instance.collection('devices');

  Stream<QuerySnapshot> streamUserDevices(String userId) {
    return devices.where('userID', isEqualTo: userId).snapshots();
  }

  Future<void> createDevice(Map<String, dynamic> data) async {
    await devices.add(data);
  }

  Future<void> updateDevice(String id, Map<String, dynamic> data) async {
    await devices.doc(id).update(data);
  }

  Future<void> deleteDevice(String id) async {
    await devices.doc(id).delete();
  }
}
