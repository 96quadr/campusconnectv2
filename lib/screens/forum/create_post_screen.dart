import 'package:flutter/material.dart';
import '../../models/forum_model.dart';
import '../../models/user_model.dart';  // ADD THIS
import '../../services/firestore_service.dart';
import '../../services/auth_service.dart';

class CreatePostScreen extends StatefulWidget {
  final String channelId;

  const CreatePostScreen({required this.channelId});

  @override
  _CreatePostScreenState createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends State<CreatePostScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();
  final FirestoreService _firestoreService = FirestoreService();
  final AuthService _authService = AuthService();
  bool _isSubmitting = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('New Post'),
        actions: [
          TextButton(
            onPressed: _isSubmitting ? null : _submit,
            child: Text(
              'POST',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _titleController,
                decoration: InputDecoration(
                  labelText: 'Title',
                  hintText: 'What\'s on your mind?',
                  border: OutlineInputBorder(),
                ),
                validator: (v) => v!.isEmpty ? 'Title is required' : null,
              ),
              SizedBox(height: 16),
              TextFormField(
                controller: _contentController,
                decoration: InputDecoration(
                  labelText: 'Content',
                  hintText: 'Describe your question or topic...',
                  border: OutlineInputBorder(),
                  alignLabelWithHint: true,
                ),
                maxLines: 10,
                validator: (v) => v!.isEmpty ? 'Content is required' : null,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    try {
      final userData = await _authService.getUserData(_authService.currentUser!.uid);
      final user = userData as UserModel;  // CAST TO UserModel

      final post = ForumPost(
        id: '',
        channelId: widget.channelId,
        authorId: user.uid,
        authorName: user.fullName,
        authorAvatar: user.profileImage,
        title: _titleController.text,
        content: _contentController.text,
        createdAt: DateTime.now(),
      );

      await _firestoreService.createPost(post);
      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to create post: $e')),
      );
    } finally {
      setState(() => _isSubmitting = false);
    }
  }
}