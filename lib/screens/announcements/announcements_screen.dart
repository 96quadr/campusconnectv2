import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import '../../models/announcement_model.dart';
import '../../services/firestore_service.dart';

class AnnouncementsScreen extends StatelessWidget {
  final bool isAdmin;
  final String? currentUserId;

  const AnnouncementsScreen({
    Key? key,
    this.isAdmin = false,
    this.currentUserId,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final firestoreService = FirestoreService();

    return Scaffold(
      appBar: AppBar(
        title: Text('Announcements'),
      ),
      body: StreamBuilder<List<AnnouncementModel>>(
        stream: firestoreService.getAnnouncements(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return Center(child: CircularProgressIndicator());
          }

          final announcements = snapshot.data!;

          if (announcements.isEmpty) {
            return Center(child: Text('No announcements yet'));
          }

          return ListView.builder(
            itemCount: announcements.length,
            itemBuilder: (context, index) {
              final announcement = announcements[index];

              return Card(
                margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: ListTile(
                  leading: Icon(
                    Icons.campaign,
                    color: announcement.isImportant ? Colors.red : Colors.indigo,
                  ),
                  title: Text(announcement.title),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(announcement.category),
                      Text(
                        DateFormat('MMM d, y').format(announcement.postedAt),
                        style: TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                    ],
                  ),
                  trailing: isAdmin
                      ? IconButton(
                    icon: Icon(Icons.delete, color: Colors.red),
                    onPressed: () => _confirmDelete(
                      context,
                      'Delete Announcement?',
                      'Are you sure you want to delete "${announcement.title}"?',
                          () => _deleteAnnouncement(context, announcement.id),
                    ),
                  )
                      : null,
                  onTap: () {
                    // Show detail view
                    showDialog(
                      context: context,
                      builder: (_) => AlertDialog(
                        title: Text(announcement.title),
                        content: SingleChildScrollView(
                          child: Text(announcement.content),
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: Text('Close'),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _confirmDelete(
      BuildContext context,
      String title,
      String message,
      VoidCallback onConfirm,
      ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      onConfirm();
    }
  }

  Future<void> _deleteAnnouncement(BuildContext context, String id) async {
    try {
      await FirebaseFirestore.instance
          .collection('announcements')
          .doc(id)
          .delete();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Announcement deleted')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error deleting: $e')),
      );
    }
  }
}