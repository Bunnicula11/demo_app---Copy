import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'profile_page.dart';
import 'notifications_page.dart';
import 'full_sensitivity_page.dart';
import 'no_sensitivity_page.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

final List<Widget> _pages = [
  const HomeContent(),
  const NotificationsPage(),
  const ProfilePage(
    onToggleTheme: null,  // Add this
    themeMode: null,       // Add this
  ),
];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_currentIndex],
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, -3),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) => setState(() => _currentIndex = index),
          backgroundColor: const Color(0xFF1F1C2C),
          selectedItemColor: Colors.white,
          unselectedItemColor: Colors.white54,
          type: BottomNavigationBarType.fixed,
          elevation: 0,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_rounded),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.notifications_rounded),
              label: 'Alerts',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_rounded),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}

class HomeContent extends StatefulWidget {
  const HomeContent({super.key});

  @override
  State<HomeContent> createState() => _HomeContentState();
}

class _HomeContentState extends State<HomeContent> with SingleTickerProviderStateMixin {
  bool fullSensitivityActive = false;
  bool noSensitivityActive = false;
  String? selectedDeviceId;
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _sendCommand(String direction) async {
    if (selectedDeviceId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a device first'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    _animationController.forward().then((_) => _animationController.reverse());

    try {
      await FirebaseFirestore.instance
          .collection('devices')
          .doc(selectedDeviceId)
          .collection('commands')
          .add({
        'action': direction,
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Command sent: $direction'),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 1),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _toggleFullSensitivity(bool value) async {
    setState(() => fullSensitivityActive = value);
    
    if (value) {
      final result = await Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const FullSensitivityPage()),
      );
      
      if (result == null || result == false) {
        setState(() => fullSensitivityActive = false);
      }
    }
  }

  Future<void> _toggleNoSensitivity(bool value) async {
    setState(() => noSensitivityActive = value);
    
    if (value) {
      final result = await Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const NoSensitivityPage()),
      );
      
      if (result == null || result == false) {
        setState(() => noSensitivityActive = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid ?? 'demo_user';

    return Container(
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
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Image.asset('assets/logo.png', height: 40),
                  ),
                  const SizedBox(width: 12),
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'EchoGuard',
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        'Sound Detection System',
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            Expanded(
              child: Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(30),
                    topRight: Radius.circular(30),
                  ),
                ),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      // Device Selector
                      StreamBuilder<QuerySnapshot>(
                        stream: FirebaseFirestore.instance
                            .collection('devices')
                            .where('userID', isEqualTo: uid)
                            .snapshots(),
                        builder: (context, snapshot) {
                          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                            return Container(
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                color: Colors.orange[50],
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: Colors.orange[200]!),
                              ),
                              child: const Row(
                                children: [
                                  Icon(Icons.info_outline, color: Colors.orange),
                                  SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      'No devices found. Add a device in Profile.',
                                      style: TextStyle(color: Colors.orange),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }

                          final devices = snapshot.data!.docs;
                          return Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [Colors.blue[50]!, Colors.blue[100]!],
                              ),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Select Device',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF1F1C2C),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                DropdownButtonFormField<String>(
                                  value: selectedDeviceId,
                                  decoration: InputDecoration(
                                    filled: true,
                                    fillColor: Colors.white,
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      borderSide: BorderSide.none,
                                    ),
                                    prefixIcon: const Icon(Icons.camera_alt),
                                  ),
                                  hint: const Text('Choose a device'),
                                  items: devices.map((doc) {
                                    final data = doc.data() as Map<String, dynamic>;
                                    return DropdownMenuItem(
                                      value: doc.id,
                                      child: Text(data['name'] ?? 'Unnamed'),
                                    );
                                  }).toList(),
                                  onChanged: (value) {
                                    setState(() => selectedDeviceId = value);
                                  },
                                ),
                              ],
                            ),
                          );
                        },
                      ),

                      const SizedBox(height: 32),

                      // Camera Control Title
                      const Text(
                        'Camera Control',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1F1C2C),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Move camera left or right',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Left/Right Controls Only
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          ScaleTransition(
                            scale: Tween<double>(begin: 1.0, end: 0.9).animate(_animationController),
                            child: Container(
                              decoration: BoxDecoration(
                                color: const Color(0xFF1F1C2C),
                                borderRadius: BorderRadius.circular(20),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.2),
                                    blurRadius: 10,
                                    offset: const Offset(0, 5),
                                  ),
                                ],
                              ),
                              child: IconButton(
                                onPressed: () => _sendCommand('left'),
                                icon: const Icon(Icons.arrow_back_rounded, size: 40, color: Colors.white),
                                padding: const EdgeInsets.all(20),
                              ),
                            ),
                          ),
                          const SizedBox(width: 80),
                          ScaleTransition(
                            scale: Tween<double>(begin: 1.0, end: 0.9).animate(_animationController),
                            child: Container(
                              decoration: BoxDecoration(
                                color: const Color(0xFF1F1C2C),
                                borderRadius: BorderRadius.circular(20),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.2),
                                    blurRadius: 10,
                                    offset: const Offset(0, 5),
                                  ),
                                ],
                              ),
                              child: IconButton(
                                onPressed: () => _sendCommand('right'),
                                icon: const Icon(Icons.arrow_forward_rounded, size: 40, color: Colors.white),
                                padding: const EdgeInsets.all(20),
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 48),

                      // Sensitivity Modes
                      const Text(
                        'Sensitivity Modes',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1F1C2C),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Full Sensitivity
                      Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: fullSensitivityActive
                                ? [Colors.blue[400]!, Colors.blue[600]!]
                                : [Colors.grey[200]!, Colors.grey[300]!],
                          ),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                          leading: Icon(
                            Icons.tune_rounded,
                            color: fullSensitivityActive ? Colors.white : Colors.grey[700],
                            size: 32,
                          ),
                          title: Text(
                            'Full Sensitivity',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 17,
                              color: fullSensitivityActive ? Colors.white : Colors.black87,
                            ),
                          ),
                          subtitle: Text(
                            'Maximum detection range',
                            style: TextStyle(
                              color: fullSensitivityActive ? Colors.white70 : Colors.grey[600],
                            ),
                          ),
                          trailing: Switch(
                            value: fullSensitivityActive,
                            onChanged: _toggleFullSensitivity,
                            activeColor: Colors.white,
                          ),
                        ),
                      ),

                      const SizedBox(height: 16),

                      // No Sensitivity
                      Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: noSensitivityActive
                                ? [Colors.red[400]!, Colors.red[600]!]
                                : [Colors.grey[200]!, Colors.grey[300]!],
                          ),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                          leading: Icon(
                            Icons.block_rounded,
                            color: noSensitivityActive ? Colors.white : Colors.grey[700],
                            size: 32,
                          ),
                          title: Text(
                            'No Sensitivity',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 17,
                              color: noSensitivityActive ? Colors.white : Colors.black87,
                            ),
                          ),
                          subtitle: Text(
                            'Disable all detection',
                            style: TextStyle(
                              color: noSensitivityActive ? Colors.white70 : Colors.grey[600],
                            ),
                          ),
                          trailing: Switch(
                            value: noSensitivityActive,
                            onChanged: _toggleNoSensitivity,
                            activeColor: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}