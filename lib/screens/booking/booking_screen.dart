import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class BookingScreen extends StatelessWidget {
  final bool isAdmin;
  final String? currentUserId;

  const BookingScreen({
    Key? key,
    this.isAdmin = false,
    this.currentUserId,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Bookings'),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('bookings')
            .orderBy('date')
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return Center(child: CircularProgressIndicator());
          }

          final bookings = snapshot.data!.docs;

          if (bookings.isEmpty) {
            return Center(child: Text('No booking slots available'));
          }

          return ListView.builder(
            itemCount: bookings.length,
            itemBuilder: (context, index) {
              final booking = bookings[index];
              final data = booking.data() as Map<String, dynamic>;
              final date = (data['date'] as Timestamp).toDate();

              return Card(
                margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: ListTile(
                  title: Text(data['title'] ?? 'Untitled'),
                  subtitle: Text(
                    '${DateFormat('MMM d, y').format(date)}\n'
                        '${data['venue'] ?? 'No venue'}\n'
                        'Capacity: ${data['bookedCount'] ?? 0}/${data['capacity'] ?? 0}',
                  ),
                  isThreeLine: true,
                  trailing: isAdmin
                      ? IconButton(
                    icon: Icon(Icons.delete, color: Colors.red),
                    onPressed: () => _confirmDelete(
                      context,
                      'Delete Booking Slot?',
                      'Are you sure you want to delete "${data['title']}"?',
                          () => _deleteBooking(context, booking.id),
                    ),
                  )
                      : ElevatedButton(
                    onPressed: (data['bookedCount'] ?? 0) >= (data['capacity'] ?? 0)
                        ? null
                        : () => _bookSlot(context, booking.id),
                    child: Text('Book'),
                  ),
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

  Future<void> _deleteBooking(BuildContext context, String id) async {
    try {
      await FirebaseFirestore.instance
          .collection('bookings')
          .doc(id)
          .delete();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Booking slot deleted')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error deleting: $e')),
      );
    }
  }

  Future<void> _bookSlot(BuildContext context, String bookingId) async {
    try {
      final doc = FirebaseFirestore.instance.collection('bookings').doc(bookingId);

      await FirebaseFirestore.instance.runTransaction((transaction) async {
        final snapshot = await transaction.get(doc);
        final data = snapshot.data() as Map<String, dynamic>;

        final currentCount = data['bookedCount'] ?? 0;
        final capacity = data['capacity'] ?? 0;

        if (currentCount >= capacity) {
          throw Exception('Slot is full');
        }

        transaction.update(doc, {
          'bookedCount': currentCount + 1,
        });
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Booked successfully!')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Booking failed: $e')),
      );
    }
  }
}