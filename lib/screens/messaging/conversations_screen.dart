import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../services/firestore_service.dart';
import '../../services/auth_service.dart';
import '../../models/messages_model.dart';
import 'chat_screen.dart';
import 'new_conversation_screen.dart';


class ConversationsScreen extends StatelessWidget {
  final FirestoreService _firestoreService = FirestoreService();
  final AuthService _authService = AuthService();

  @override
  Widget build(BuildContext context) {
    final currentUserId = _authService.currentUser!.uid;

    return Scaffold(
      appBar: AppBar(
        title: Text('Messages'),
        actions: [
          IconButton(
            icon: Icon(Icons.add),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => NewConversationScreen()),
            ),
          ),
        ],
      ),
      body: StreamBuilder<List<Conversation>>(
        stream: _firestoreService.getUserConversations(currentUserId),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return Center(child: CircularProgressIndicator());

          final conversations = snapshot.data!;
          if (conversations.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.message_outlined, size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text('No messages yet', style: TextStyle(color: Colors.grey)),
                  SizedBox(height: 8),
                  TextButton(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => NewConversationScreen()),
                    ),
                    child: Text('Start a conversation'),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            itemCount: conversations.length,
            itemBuilder: (context, index) {
              final conv = conversations[index];
              final otherName = conv.getOtherParticipantName(currentUserId);
              final hasUnread = conv.lastMessageSenderId != currentUserId && conv.unreadCount > 0;

              return ListTile(
                leading: Stack(
                  children: [
                    CircleAvatar(
                      backgroundColor: Colors.indigo[100],
                      child: Text(otherName[0].toUpperCase(), style: TextStyle(color: Colors.indigo)),
                    ),
                    if (hasUnread)
                      Positioned(
                        right: 0,
                        top: 0,
                        child: Container(
                          width: 12,
                          height: 12,
                          decoration: BoxDecoration(
                            color: Colors.red,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2),
                          ),
                        ),
                      ),
                  ],
                ),
                title: Text(
                  otherName,
                  style: TextStyle(fontWeight: hasUnread ? FontWeight.bold : FontWeight.normal),
                ),
                subtitle: Text(
                  conv.lastMessageText ?? 'No messages yet',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: hasUnread ? Colors.black : Colors.grey,
                    fontWeight: hasUnread ? FontWeight.w600 : FontWeight.normal,
                  ),
                ),
                trailing: conv.lastMessageTime != null
                    ? Text(
                  DateFormat('HH:mm').format(conv.lastMessageTime!),
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                )
                    : null,
                onTap: () {
                  _firestoreService.markConversationAsRead(conv.id);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ChatScreen(conversation: conv),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}

// Fixed NewConversationScreen as a StatelessWidget
class NewConversationScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('New Conversation')),
      body: Center(
        child: Text(
          'Start a new conversation here',
          style: TextStyle(fontSize: 18),
        ),
      ),
    );
  }
}