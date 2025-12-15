import 'package:flutter/material.dart';
import '../services/database_service.dart';
import 'package:firebase_auth/firebase_auth.dart'; // Required to get the current user

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  // 1. Controllers for text fields
  final nameController = TextEditingController();
  final deptController = TextEditingController();
  final semesterController = TextEditingController();

  // 2. Get the current authenticated user
  final User? currentUser = FirebaseAuth.instance.currentUser;
  
  // 3. State variables
  bool isLoading = true;
  
  @override
  void initState() {
    super.initState();
    // Start loading profile data immediately
    _loadUserProfile(); 
  }

  @override
  void dispose() {
    // Dispose controllers to prevent memory leaks
    nameController.dispose();
    deptController.dispose();
    semesterController.dispose();
    super.dispose();
  }

  // =========================================================
  // Async Functions
  // =========================================================

  Future<void> _loadUserProfile() async {
    if (currentUser == null) return; // Exit if no user is logged in

    try {
      final data = await DatabaseService().getUserProfile(currentUser!.uid);
      
      // Update the UI with loaded data
      if (mounted) {
        setState(() {
          nameController.text = data?['name'] ?? '';
          deptController.text = data?['department'] ?? '';
          semesterController.text = data?['semester'] ?? '';
          isLoading = false;
        });
      }
    } catch (e) {
      print("Error loading profile: $e");
      if (mounted) {
        setState(() {
          isLoading = false;
        });
        // Optionally show a failure message to the user
      }
    }
  }

  Future<void> _saveUserProfile() async {
    if (currentUser == null) return;
    
    // Temporarily disable the save button by setting a loading state
    setState(() {
      isLoading = true; 
    });

    try {
      // Execute the save operation
      await DatabaseService().saveUserProfile(currentUser!.uid, {
        'name': nameController.text,
        'department': deptController.text,
        'semester': semesterController.text,
        'email': currentUser!.email, // Save email from the user object
      });
      
      // Show success message
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile saved successfully!')),
      );

    } catch (e) {
      print("Error saving profile: $e");
      // Show error message
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to save profile.')),
      );
    } finally {
      // Re-enable the save button
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D1117),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1B1F2A),
        title: const Text('Profile'),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.white))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Name Field
                  TextField(
                    controller: nameController,
                    decoration: const InputDecoration(
                      labelText: 'Full Name',
                      labelStyle: TextStyle(color: Colors.white70),
                      enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: Color(0xFF1B1F2A))),
                      focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.blue)),
                    ),
                    style: const TextStyle(color: Colors.white),
                  ),
                  const SizedBox(height: 16),
                  
                  // Department Field
                  TextField(
                    controller: deptController,
                    decoration: const InputDecoration(
                      labelText: 'Department',
                      labelStyle: TextStyle(color: Colors.white70),
                      enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: Color(0xFF1B1F2A))),
                      focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.blue)),
                    ),
                    style: const TextStyle(color: Colors.white),
                  ),
                  const SizedBox(height: 16),

                  // Semester Field
                  TextField(
                    controller: semesterController,
                    decoration: const InputDecoration(
                      labelText: 'Semester',
                      labelStyle: TextStyle(color: Colors.white70),
                      enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: Color(0xFF1B1F2A))),
                      focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.blue)),
                    ),
                    style: const TextStyle(color: Colors.white),
                  ),
                  const SizedBox(height: 32),

                  // Save Button
                  ElevatedButton(
                    onPressed: isLoading ? null : _saveUserProfile, // Disable button while loading
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: Text(
                      isLoading ? 'Saving...' : 'Save Profile',
                      style: const TextStyle(fontSize: 18, color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}