import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
//import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';

class ActivityLogPage extends StatelessWidget {
  const ActivityLogPage({super.key});

  String _formatTimestamp(Timestamp? timestamp) {
    if (timestamp == null) return 'Unknown time';
    return DateFormat('MMM d, y • h:mm a').format(timestamp.toDate());
  }

  IconData _getActivityIcon(String? action) {
    switch (action?.toLowerCase()) {
      case 'left':
        return Icons.arrow_back;
      case 'right':
        return Icons.arrow_forward;
      case 'sensitivity_changed':
        return Icons.tune;
      case 'device_enabled':
        return Icons.power_settings_new;
      case 'device_disabled':
        return Icons.power_off;
      case 'alert':
        return Icons.warning_amber;
      default:
        return Icons.circle;
    }
  }

  Color _getActivityColor(String? action) {
    switch (action?.toLowerCase()) {
      case 'left':
      case 'right':
        return Colors.blue;
      case 'sensitivity_changed':
        return Colors.orange;
      case 'device_enabled':
        return Colors.green;
      case 'device_disabled':
        return Colors.red;
      case 'alert':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

@override
Widget build(BuildContext context) {
  // DELETE THIS LINE:
  // final uid = FirebaseAuth.instance.currentUser?.uid ?? 'demo_user';

  return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF1F1C2C), Color(0xFF928DAB)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                    ),
                    const Icon(Icons.history, color: Colors.white, size: 28),
                    const SizedBox(width: 12),
                    const Text(
                      'Activity Log',
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),

              // Activity List
              Expanded(
                child: Container(
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(30),
                      topRight: Radius.circular(30),
                    ),
                  ),
                  child: StreamBuilder<QuerySnapshot>(
                    stream: FirebaseFirestore.instance
                        .collectionGroup('commands')
                        .orderBy('createdAt', descending: true)
                        .limit(100)
                        .snapshots(),
                    builder: (context, snapshot) {
                      if (snapshot.hasError) {
                        return Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.error_outline, size: 64, color: Colors.red[300]),
                              const SizedBox(height: 16),
                              const Text('Error loading activity log'),
                            ],
                          ),
                        );
                      }

                      if (!snapshot.hasData) {
                        return const Center(child: CircularProgressIndicator());
                      }

                      final activities = snapshot.data!.docs;

                      if (activities.isEmpty) {
                        return Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.history, size: 80, color: Colors.grey[300]),
                              const SizedBox(height: 16),
                              Text(
                                'No activity yet',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.grey[600],
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Device activities will appear here',
                                style: TextStyle(color: Colors.grey[500]),
                              ),
                            ],
                          ),
                        );
                      }

                      return ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: activities.length,
                        itemBuilder: (context, index) {
                          final activity = activities[index].data() as Map<String, dynamic>;
                          final action = activity['action'] ?? 'unknown';
                          final timestamp = activity['createdAt'] as Timestamp?;
                          
                          // Extract device ID from the path
                          final path = activities[index].reference.path;
                          final deviceId = path.split('/')[1];

                          return FutureBuilder<DocumentSnapshot>(
                            future: FirebaseFirestore.instance
                                .collection('devices')
                                .doc(deviceId)
                                .get(),
                            builder: (context, deviceSnapshot) {
                              String deviceName = 'Unknown Device';
                              if (deviceSnapshot.hasData && deviceSnapshot.data!.exists) {
                                deviceName = (deviceSnapshot.data!.data() as Map<String, dynamic>)['name'] ?? 'Unknown Device';
                              }

                              return Container(
                                margin: const EdgeInsets.only(bottom: 12),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(16),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.05),
                                      blurRadius: 10,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                  border: Border.all(
                                    color: _getActivityColor(action).withOpacity(0.3),
                                    width: 2,
                                  ),
                                ),
                                child: ListTile(
                                  contentPadding: const EdgeInsets.all(16),
                                  leading: Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: _getActivityColor(action).withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Icon(
                                      _getActivityIcon(action),
                                      color: _getActivityColor(action),
                                      size: 24,
                                    ),
                                  ),
                                  title: Text(
                                    action.toUpperCase(),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                  subtitle: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const SizedBox(height: 4),
                                      Row(
                                        children: [
                                          Icon(Icons.camera_alt, size: 14, color: Colors.grey[600]),
                                          const SizedBox(width: 4),
                                          Text(
                                            deviceName,
                                            style: TextStyle(color: Colors.grey[700]),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                      Row(
                                        children: [
                                          Icon(Icons.access_time, size: 14, color: Colors.grey[600]),
                                          const SizedBox(width: 4),
                                          Text(
                                            _formatTimestamp(timestamp),
                                            style: TextStyle(color: Colors.grey[600], fontSize: 12),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          );
                        },
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}