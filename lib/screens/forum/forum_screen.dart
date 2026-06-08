import 'package:flutter/material.dart';
import '../../services/firestore_service.dart';
import '../../models/forum_model.dart';
import 'channel_screen.dart';

class ForumScreen extends StatelessWidget {
  final FirestoreService _firestoreService = FirestoreService();

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text('Community Forum'),
          bottom: TabBar(
            tabs: [
              Tab(text: 'All'),
              Tab(text: 'Departments'),
              Tab(text: 'General'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _ChannelList(category: null),
            _ChannelList(category: 'department'),
            _ChannelList(category: 'general'),
          ],
        ),
      ),
    );
  }
}

class _ChannelList extends StatelessWidget {
  final String? category;
  final FirestoreService _firestoreService = FirestoreService();

  _ChannelList({this.category});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<ForumChannel>>(
      stream: _firestoreService.getForumChannels(category: category),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return Center(child: CircularProgressIndicator());

        final channels = snapshot.data!;
        return ListView.builder(
          padding: EdgeInsets.all(16),
          itemCount: channels.length,
          itemBuilder: (context, index) {
            final channel = channels[index];
            return Card(
              margin: EdgeInsets.only(bottom: 12),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: Colors.indigo[100],
                  child: Icon(Icons.forum, color: Colors.indigo),
                ),
                title: Text(channel.name, style: TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text(channel.description, maxLines: 2, overflow: TextOverflow.ellipsis),
                trailing: Chip(
                  label: Text('${channel.postCount} posts', style: TextStyle(fontSize: 12)),
                ),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ChannelScreen(channel: channel),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}