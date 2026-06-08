import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../services/firestore_service.dart';
import '../../services/auth_service.dart';
import '../../models/forum_model.dart';
import 'create_post_screen.dart';
import 'post_detail_screen.dart';

class ChannelScreen extends StatelessWidget {
  final ForumChannel channel;
  final FirestoreService _firestoreService = FirestoreService();

  ChannelScreen({required this.channel});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(channel.name)),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => CreatePostScreen(channelId: channel.id)),
        ),
        child: Icon(Icons.add),
      ),
      body: StreamBuilder<List<ForumPost>>(
        stream: _firestoreService.getChannelPosts(channel.id),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return Center(child: CircularProgressIndicator());

          final posts = snapshot.data!;
          if (posts.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.chat_bubble_outline, size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text('No posts yet. Be the first!', style: TextStyle(color: Colors.grey)),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: EdgeInsets.all(16),
            itemCount: posts.length,
            itemBuilder: (context, index) => _PostCard(post: posts[index]),
          );
        },
      ),
    );
  }
}

class _PostCard extends StatelessWidget {
  final ForumPost post;
  final FirestoreService _firestoreService = FirestoreService();
  final AuthService _authService = AuthService();

  _PostCard({required this.post});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => PostDetailScreen(post: post)),
        ),
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (post.isPinned)
                Row(
                  children: [
                    Icon(Icons.push_pin, size: 16, color: Colors.indigo),
                    SizedBox(width: 4),
                    Text('Pinned', style: TextStyle(color: Colors.indigo, fontSize: 12)),
                  ],
                ),
              Text(
                post.title,
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 8),
              Text(
                post.content,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: Colors.grey[700]),
              ),
              SizedBox(height: 12),
              Row(
                children: [
                  CircleAvatar(
                    radius: 12,
                    backgroundColor: Colors.indigo[100],
                    child: Text(post.authorName[0].toUpperCase(), style: TextStyle(fontSize: 10, color: Colors.indigo)),
                  ),
                  SizedBox(width: 8),
                  Text(post.authorName, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
                  Spacer(),
                  Icon(Icons.chat_bubble_outline, size: 16, color: Colors.grey),
                  SizedBox(width: 4),
                  Text('${post.replyCount}', style: TextStyle(fontSize: 12, color: Colors.grey)),
                  SizedBox(width: 16),
                  Icon(Icons.thumb_up_outlined, size: 16, color: Colors.grey),
                  SizedBox(width: 4),
                  Text('${post.reactionCount}', style: TextStyle(fontSize: 12, color: Colors.grey)),
                  SizedBox(width: 16),
                  Text(
                    DateFormat('MMM d').format(post.createdAt),
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}