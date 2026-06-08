import 'package:flutter/material.dart';
import '../../services/firestore_service.dart';
import '../../services/auth_service.dart';
import '../../models/user_model.dart';
import '../../models/messages_model.dart';
import 'chat_screen.dart';

class NewConversationScreen extends StatelessWidget {
  final FirestoreService _firestoreService = FirestoreService();
  final AuthService _authService = AuthService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('New Conversation')),
      body: StreamBuilder<List<UserModel>>(
        stream: _firestoreService.getStaffUsers(),
        builder: (context, snapshot) {
          if (!snapshot.hasData)
            return Center(child: CircularProgressIndicator());

          final staff = snapshot.data!;
          return ListView.builder(
            itemCount: staff.length,
            itemBuilder: (context, index) {
              final user = staff[index];
              return ListTile(
                leading: CircleAvatar(
                  child: Text(user.fullName[0].toUpperCase()),
                ),
                title: Text(user.fullName),
                subtitle: Text(user.email),
                onTap: () => _startConversation(context, user),
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _startConversation(
      BuildContext context, UserModel otherUser) async {
    final currentUser =
    await _authService.getUserData(_authService.currentUser!.uid);

    final convId = await _firestoreService.createConversation(
      [currentUser!.uid, otherUser.uid],
      {
        currentUser.uid: currentUser.fullName,
        otherUser.uid: otherUser.fullName
      },
      {
        currentUser.uid: currentUser.profileImage,
        otherUser.uid: otherUser.profileImage
      },
    );

    final conv = await _firestoreService.getConversation(convId);

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => ChatScreen(conversation: conv),
      ),
    );
  }
}