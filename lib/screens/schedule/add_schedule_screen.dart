import 'package:flutter/material.dart';
import '../../models/schedule_model.dart';
import '../../services/firestore_service.dart';
import '../../services/auth_service.dart';

class AddScheduleScreen extends StatefulWidget {
  @override
  _AddScheduleScreenState createState() => _AddScheduleScreenState();
}

class _AddScheduleScreenState extends State<AddScheduleScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _venueController = TextEditingController();
  final _descController = TextEditingController();
  String _selectedType = 'lecture';
  DateTime _selectedDate = DateTime.now();
  TimeOfDay _startTime = TimeOfDay(hour: 9, minute: 0);
  TimeOfDay? _endTime;
  final FirestoreService _firestoreService = FirestoreService();
  final AuthService _authService = AuthService();
  bool _isSaving = false; // ADD THIS

  final List<Map<String, dynamic>> _types = [
    {'value': 'lecture', 'label': 'Lecture', 'color': Colors.blue},
    {'value': 'exam', 'label': 'Examination', 'color': Colors.red},
    {'value': 'assignment', 'label': 'Assignment Due', 'color': Colors.orange},
    {'value': 'deadline', 'label': 'Deadline', 'color': Colors.purple},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Add to Schedule')),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _titleController,
                decoration: InputDecoration(
                  labelText: 'Title',
                  border: OutlineInputBorder(),
                ),
                validator: (v) => v!.isEmpty ? 'Required' : null,
              ),
              SizedBox(height: 16),
              Text('Event Type', style: TextStyle(fontWeight: FontWeight.w500)),
              SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: _types.map((type) => ChoiceChip(
                  label: Text(type['label']),
                  selected: _selectedType == type['value'],
                  onSelected: (selected) => setState(() => _selectedType = type['value']),
                  selectedColor: type['color'].withOpacity(0.2),
                )).toList(),
              ),
              SizedBox(height: 16),
              ListTile(
                title: Text('Date'),
                subtitle: Text('${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}'),
                trailing: Icon(Icons.calendar_today),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8), side: BorderSide(color: Colors.grey)),
                onTap: () async {
                  final date = await showDatePicker(
                    context: context,
                    initialDate: _selectedDate,
                    firstDate: DateTime(2020), // CHANGED from 2024
                    lastDate: DateTime(2030), // CHANGED from 2025
                  );
                  if (date != null) setState(() => _selectedDate = date);
                },
              ),
              SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: ListTile(
                      title: Text('Start Time'),
                      subtitle: Text(_startTime.format(context)),
                      trailing: Icon(Icons.access_time),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8), side: BorderSide(color: Colors.grey)),
                      onTap: () async {
                        final time = await showTimePicker(
                          context: context,
                          initialTime: _startTime,
                        );
                        if (time != null) setState(() => _startTime = time);
                      },
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: ListTile(
                      title: Text('End Time'),
                      subtitle: Text(_endTime?.format(context) ?? 'Optional'),
                      trailing: Icon(Icons.access_time),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8), side: BorderSide(color: Colors.grey)),
                      onTap: () async {
                        final time = await showTimePicker(
                          context: context,
                          initialTime: TimeOfDay(hour: _startTime.hour + 1, minute: _startTime.minute),
                        );
                        if (time != null) setState(() => _endTime = time);
                      },
                    ),
                  ),
                ],
              ),
              SizedBox(height: 16),
              TextFormField(
                controller: _venueController,
                decoration: InputDecoration(
                  labelText: 'Venue (Optional)',
                  border: OutlineInputBorder(),
                ),
              ),
              SizedBox(height: 16),
              TextFormField(
                controller: _descController,
                decoration: InputDecoration(
                  labelText: 'Description (Optional)',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
              ),
              SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _isSaving ? null : _save, // CHANGED - disable when saving
                  child: _isSaving // CHANGED - show loading
                      ? CircularProgressIndicator(color: Colors.white)
                      : Text('SAVE EVENT'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true); // ADD THIS

    try {
      final startDateTime = DateTime(
        _selectedDate.year,
        _selectedDate.month,
        _selectedDate.day,
        _startTime.hour,
        _startTime.minute,
      );

      final endDateTime = _endTime != null ? DateTime(
        _selectedDate.year,
        _selectedDate.month,
        _selectedDate.day,
        _endTime!.hour,
        _endTime!.minute,
      ) : null;

      final item = ScheduleItem(
        id: '',
        userId: _authService.currentUser!.uid,
        title: _titleController.text,
        type: _selectedType,
        venue: _venueController.text.isEmpty ? null : _venueController.text,
        description: _descController.text.isEmpty ? null : _descController.text,
        startTime: startDateTime,
        endTime: endDateTime,
        createdAt: DateTime.now(),
      );

      await _firestoreService.addScheduleItem(item);

      // ADD SUCCESS FEEDBACK
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Event saved successfully!'),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context);
    } catch (e) {
      // ADD ERROR FEEDBACK
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to save event: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() => _isSaving = false); // ADD THIS
    }
  }
}