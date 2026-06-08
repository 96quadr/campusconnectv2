import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import '../../services/firestore_service.dart';
import '../../models/schedule_model.dart';

class ScheduleScreen extends StatelessWidget {
  final String? currentUserId;

  const ScheduleScreen({
    Key? key,
    this.currentUserId,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final firestoreService = FirestoreService();

    return Scaffold(
      appBar: AppBar(
        title: Text('My Schedule'),
      ),
      body: StreamBuilder<List<ScheduleItem>>(
        stream: firestoreService.getUserSchedule(currentUserId ?? ''),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return Center(child: CircularProgressIndicator());
          }

          final items = snapshot.data!;

          if (items.isEmpty) {
            return Center(child: Text('No schedule items'));
          }

          return ListView.builder(
            itemCount: items.length,
            itemBuilder: (context, index) {
              final item = items[index];
              final isOwner = item.userId == currentUserId;

              return Card(
                margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: ListTile(
                  leading: Container(
                    width: 4,
                    color: item.typeColor,
                  ),
                  title: Text(item.title),
                  subtitle: Text(
                    '${DateFormat('MMM d, y HH:mm').format(item.startTime)}\n'
                        '${item.venue ?? 'No venue'}',
                  ),
                  isThreeLine: true,
                  trailing: isOwner
                      ? Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: Icon(Icons.edit, color: Colors.blue),
                        onPressed: () => _showAddScheduleDialog(
                          context,
                          schedule: item,
                        ),
                      ),
                      IconButton(
                        icon: Icon(Icons.delete, color: Colors.red),
                        onPressed: () => _confirmDelete(
                          context,
                          'Delete Schedule Item?',
                          'Are you sure you want to delete "${item.title}"?',
                              () => _deleteScheduleItem(context, item.id),
                        ),
                      ),
                    ],
                  )
                      : null,
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddScheduleDialog(context),
        child: Icon(Icons.add),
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

  Future<void> _deleteScheduleItem(BuildContext context, String id) async {
    try {
      await FirebaseFirestore.instance
          .collection('schedule')
          .doc(id)
          .delete();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Schedule item deleted')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error deleting: $e')),
      );
    }
  }

  // ✅ CORRECTED: Full working form instead of placeholder
  void _showAddScheduleDialog(BuildContext context, {ScheduleItem? schedule}) {
    final isEditing = schedule != null;
    final formKey = GlobalKey<FormState>();

    // Controllers
    final titleController = TextEditingController(text: schedule?.title ?? '');
    final venueController = TextEditingController(text: schedule?.venue ?? '');
    final descriptionController = TextEditingController(text: schedule?.description ?? '');

    // Date/time values
    DateTime startTime = schedule?.startTime ?? DateTime.now();
    DateTime endTime = schedule?.endTime ?? DateTime.now().add(Duration(hours: 1));

    // Type selection
    String selectedType = schedule?.type ?? 'class';
    final List<String> types = ['class', 'exam', 'meeting', 'event', 'other'];
    final Map<String, Color> typeColors = {
      'class': Colors.blue,
      'exam': Colors.red,
      'meeting': Colors.green,
      'event': Colors.orange,
      'other': Colors.purple,
    };

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: Text(isEditing ? 'Edit Schedule' : 'Add Schedule Item'),
            content: SingleChildScrollView(
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Title
                    TextFormField(
                      controller: titleController,
                      decoration: InputDecoration(
                        labelText: 'Title *',
                        hintText: 'e.g., Mathematics 101',
                        prefixIcon: Icon(Icons.title),
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter a title';
                        }
                        return null;
                      },
                    ),
                    SizedBox(height: 16),

                    // Type selection
                    DropdownButtonFormField<String>(
                      value: selectedType,
                      decoration: InputDecoration(
                        labelText: 'Type',
                        prefixIcon: Icon(Icons.category),
                        border: OutlineInputBorder(),
                      ),
                      items: types.map((type) {
                        return DropdownMenuItem(
                          value: type,
                          child: Row(
                            children: [
                              Container(
                                width: 12,
                                height: 12,
                                decoration: BoxDecoration(
                                  color: typeColors[type],
                                  shape: BoxShape.circle,
                                ),
                              ),
                              SizedBox(width: 8),
                              Text(type[0].toUpperCase() + type.substring(1)),
                            ],
                          ),
                        );
                      }).toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setState(() => selectedType = value);
                        }
                      },
                    ),
                    SizedBox(height: 16),

                    // Venue
                    TextFormField(
                      controller: venueController,
                      decoration: InputDecoration(
                        labelText: 'Venue',
                        hintText: 'e.g., Room 101, Building A',
                        prefixIcon: Icon(Icons.location_on),
                        border: OutlineInputBorder(),
                      ),
                    ),
                    SizedBox(height: 16),

                    // Start Time
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(Icons.access_time, color: Colors.blue),
                      title: Text('Start Time'),
                      subtitle: Text(
                        DateFormat('MMM d, y HH:mm').format(startTime),
                      ),
                      trailing: TextButton(
                        onPressed: () async {
                          final date = await showDatePicker(
                            context: context,
                            initialDate: startTime,
                            firstDate: DateTime.now().subtract(Duration(days: 365)),
                            lastDate: DateTime.now().add(Duration(days: 365)),
                          );
                          if (date != null) {
                            final time = await showTimePicker(
                              context: context,
                              initialTime: TimeOfDay.fromDateTime(startTime),
                            );
                            if (time != null) {
                              setState(() {
                                startTime = DateTime(
                                  date.year,
                                  date.month,
                                  date.day,
                                  time.hour,
                                  time.minute,
                                );
                                // Ensure end time is after start time
                                if (endTime.isBefore(startTime)) {
                                  endTime = startTime.add(Duration(hours: 1));
                                }
                              });
                            }
                          }
                        },
                        child: Text('Change'),
                      ),
                    ),
                    Divider(),

                    // End Time
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(Icons.access_time_filled, color: Colors.red),
                      title: Text('End Time'),
                      subtitle: Text(
                        DateFormat('MMM d, y HH:mm').format(endTime),
                      ),
                      trailing: TextButton(
                        onPressed: () async {
                          final date = await showDatePicker(
                            context: context,
                            initialDate: endTime,
                            firstDate: startTime,
                            lastDate: DateTime.now().add(Duration(days: 365)),
                          );
                          if (date != null) {
                            final time = await showTimePicker(
                              context: context,
                              initialTime: TimeOfDay.fromDateTime(endTime),
                            );
                            if (time != null) {
                              setState(() {
                                endTime = DateTime(
                                  date.year,
                                  date.month,
                                  date.day,
                                  time.hour,
                                  time.minute,
                                );
                              });
                            }
                          }
                        },
                        child: Text('Change'),
                      ),
                    ),
                    Divider(),

                    // Description
                    TextFormField(
                      controller: descriptionController,
                      decoration: InputDecoration(
                        labelText: 'Description',
                        hintText: 'Additional details...',
                        prefixIcon: Icon(Icons.description),
                        border: OutlineInputBorder(),
                      ),
                      maxLines: 3,
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () async {
                  if (!formKey.currentState!.validate()) return;

                  try {
                    final data = {
                      'title': titleController.text.trim(),
                      'type': selectedType,
                      'venue': venueController.text.trim(),
                      'startTime': Timestamp.fromDate(startTime),
                      'endTime': Timestamp.fromDate(endTime),
                      'description': descriptionController.text.trim(),
                      'userId': currentUserId,
                      'updatedAt': Timestamp.now(),
                    };

                    if (isEditing) {
                      // Update existing
                      await FirebaseFirestore.instance
                          .collection('schedule')
                          .doc(schedule.id)
                          .update(data);

                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Schedule updated')),
                      );
                    } else {
                      // Create new
                      data['createdAt'] = Timestamp.now();
                      await FirebaseFirestore.instance
                          .collection('schedule')
                          .add(data);

                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Schedule added')),
                      );
                    }

                    Navigator.pop(dialogContext);
                  } catch (e) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Error: $e')),
                    );
                  }
                },
                child: Text(isEditing ? 'Save' : 'Add'),
              ),
            ],
          );
        },
      ),
    );
  }
}