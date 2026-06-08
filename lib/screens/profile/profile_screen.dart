import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../models/user_model.dart';
import '../../services/auth_service.dart';
import '../auth/login_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  UserModel? user;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadUser();
  }

  Future<void> loadUser() async {
    var currentUser = FirebaseAuth.instance.currentUser;

    if (currentUser == null) {
      setState(() => loading = false);
      return;
    }

    String uid = currentUser.uid;

    try {
      user = await AuthService().getUserData(uid);  // Changed from getUser to getUserData
    } catch (e) {
      debugPrint("Error loading user: $e");
    }

    setState(() => loading = false);
  }

  Future<void> logout() async {
    await AuthService().logout();
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => LoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Profile")),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : user == null
          ? const Center(child: Text("User not found"))
          : Padding(
        padding: const EdgeInsets.all(20),
        child: ListView(
          children: [
            const Icon(Icons.person, size: 100, color: Colors.blue),
            const SizedBox(height: 20),

            Text(
              user!.fullName,  // Changed from name to fullName
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            Text(
              user!.email,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16),
            ),

            const SizedBox(height: 20),
            const Divider(),

            ListTile(
              leading: const Icon(Icons.badge),
              title: const Text("Student ID"),
              subtitle: Text(user!.studentId),  // Changed from department to studentId
            ),

            ListTile(
              leading: const Icon(Icons.calendar_today),
              title: const Text("Member Since"),
              subtitle: Text(user!.createdAt.toString().split(' ')[0]),
            ),

            const Divider(height: 40),

            ElevatedButton(
              onPressed: logout,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
              ),
              child: const Text("Logout"),
            ),
          ],
        ),
      ),
    );
  }
}