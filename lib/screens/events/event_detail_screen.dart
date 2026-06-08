import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/event_model.dart';
import '../../services/firestore_service.dart';
import '../../services/auth_service.dart';
import '../announcements/announcements_screen.dart';

class EventDetailScreen extends StatelessWidget {
  final EventModel event;
  final FirestoreService _firestoreService = FirestoreService();
  final AuthService _authService = AuthService();

  EventDetailScreen({required this.event});

  @override
  Widget build(BuildContext context) {
    final bool isAttending = event.attendees.contains(_authService.currentUser?.uid);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 200,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                color: Colors.indigo,
                child: Center(
                  child: Icon(Icons.event, size: 64, color: Colors.white),
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: EdgeInsets.all(20),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.indigo[50],
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    event.category,
                    style: TextStyle(color: Colors.indigo, fontWeight: FontWeight.w600),
                  ),
                ),
                SizedBox(height: 16),
                Text(
                  event.title,
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 24),
                _buildInfoRow(Icons.calendar_today, 'Date', DateFormat('EEEE, MMMM d, y').format(event.startDate)),
                _buildInfoRow(Icons.access_time, 'Time', '${DateFormat('h:mm a').format(event.startDate)} - ${DateFormat('h:mm a').format(event.endDate)}'),
                _buildInfoRow(Icons.location_on, 'Location', event.location),
                _buildInfoRow(Icons.person, 'Organizer', event.organizer),
                SizedBox(height: 24),
                Text(
                  'About this event',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 8),
                Text(
                  event.description,
                  style: TextStyle(fontSize: 16, height: 1.6, color: Colors.grey[800]),
                ),
                SizedBox(height: 24),
                Text(
                  'Attendees (${event.attendees.length})',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 8),
                if (event.attendees.isEmpty)
                  Text('No attendees yet. Be the first!', style: TextStyle(color: Colors.grey))
                else
                  Wrap(
                    spacing: 8,
                    children: event.attendees.map((_) => CircleAvatar(
                      radius: 16,
                      backgroundColor: Colors.indigo[100],
                      child: Icon(Icons.person, size: 16, color: Colors.indigo),
                    )).toList(),
                  ),
                SizedBox(height: 100),
              ]),
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        padding: EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4)],
        ),
        child: SafeArea(
          child: isAttending
              ? ElevatedButton.icon(
            onPressed: null,
            icon: Icon(Icons.check),
            label: Text('You\'re Going'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              minimumSize: Size(double.infinity, 50),
            ),
          )
              : ElevatedButton(
            onPressed: event.isFull ? null : () => _rsvp(context),
            child: Text(event.isFull ? 'Event Full' : 'RSVP Now'),
            style: ElevatedButton.styleFrom(
              minimumSize: Size(double.infinity, 50),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: Colors.indigo, size: 20),
          ),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: TextStyle(color: Colors.grey, fontSize: 12)),
                Text(value, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _rsvp(BuildContext context) async {
    try {
      await _firestoreService.rsvpToEvent(event.id, _authService.currentUser!.uid);
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Successfully RSVP\'d!')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }
}