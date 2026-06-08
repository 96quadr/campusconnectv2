import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/forum_model.dart';
import '../../models/user_model.dart';  // ADD THIS
import '../../services/firestore_service.dart';
import '../../services/auth_service.dart';

class PostDetailScreen extends StatefulWidget {
  final ForumPost post;

  const PostDetailScreen({required this.post});

  @override
  _PostDetailScreenState createState() => _PostDetailScreenState();
}

class _PostDetailScreenState extends State<PostDetailScreen> {
  final TextEditingController _replyController = TextEditingController();
  final FirestoreService _firestoreService = FirestoreService();
  final AuthService _authService = AuthService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Discussion')),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Card(
                    color: Colors.indigo[50],
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              CircleAvatar(
                                backgroundColor: Colors.indigo,
                                child: Text(
                                  widget.post.authorName[0].toUpperCase(),
                                  style: TextStyle(color: Colors.white),
                                ),
                              ),
                              SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      widget.post.authorName,
                                      style: TextStyle(fontWeight: FontWeight.bold),
                                    ),
                                    Text(
                                      DateFormat('MMM d, y • HH:mm').format(widget.post.createdAt),
                                      style: TextStyle(fontSize: 12, color: Colors.grey),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 16),
                          Text(
                            widget.post.title,
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                          SizedBox(height: 8),
                          Text(widget.post.content, style: TextStyle(height: 1.5)),
                          SizedBox(height: 16),
                          Row(
                            children: [
                              IconButton(
                                icon: Icon(Icons.thumb_up_outlined),
                                onPressed: () => _firestoreService.addReaction(
                                  widget.post.id,
                                  _authService.currentUser!.uid,
                                  'like',
                                ),
                              ),
                              Text('${widget.post.reactionCount}'),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: 24),
                  Text(
                    'Replies (${widget.post.replyCount})',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 12),
                  StreamBuilder<List<ForumReply>>(
                    stream: _firestoreService.getPostReplies(widget.post.id),
                    builder: (context, snapshot) {
                      if (!snapshot.hasData) return CircularProgressIndicator();

                      final replies = snapshot.data!;
                      if (replies.isEmpty) {
                        return Center(
                          child: Padding(
                            padding: EdgeInsets.all(32),
                            child: Text('No replies yet. Start the conversation!', style: TextStyle(color: Colors.grey)),
                          ),
                        );
                      }

                      return Column(
                        children: replies.map((reply) => _ReplyCard(reply: reply)).toList().cast<Widget>(),
                      );
                    },
                  ),
                  SizedBox(height: 100),
                ],
              ),
            ),
          ),
          Container(
            padding: EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4)],
            ),
            child: SafeArea(
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _replyController,
                      decoration: InputDecoration(
                        hintText: 'Write a reply...',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(24)),
                        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      ),
                    ),
                  ),
                  SizedBox(width: 8),
                  IconButton(
                    icon: Icon(Icons.send, color: Colors.indigo),
                    onPressed: _submitReply,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _submitReply() async {
    if (_replyController.text.isEmpty) return;

    final userData = await _authService.getUserData(_authService.currentUser!.uid);
    final user = userData as UserModel;  // CAST TO UserModel

    final reply = ForumReply(
      id: '',
      postId: widget.post.id,
      authorId: user.uid,
      authorName: user.fullName,
      authorAvatar: user.profileImage,
      content: _replyController.text,
      createdAt: DateTime.now(),
    );

    await _firestoreService.createReply(reply);
    _replyController.clear();
    FocusScope.of(context).unfocus();
  }
}

class _ReplyCard extends StatelessWidget {
  final ForumReply reply;

  const _ReplyCard({required this.reply});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 16,
                  backgroundColor: Colors.grey[200],
                  child: Text(
                    reply.authorName[0].toUpperCase(),
                    style: TextStyle(fontSize: 12),
                  ),
                ),
                SizedBox(width: 8),
                Text(
                  reply.authorName,
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                ),
                Spacer(),
                Text(
                  DateFormat('MMM d, HH:mm').format(reply.createdAt),
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
            SizedBox(height: 8),
            Text(reply.content),
          ],
        ),
      ),
    );
  }
}