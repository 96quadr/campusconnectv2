import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:intl/intl.dart';
import '../../models/booking_model.dart';
import '../../services/firestore_service.dart';
import '../../services/auth_service.dart';

class ResourceBookingScreen extends StatefulWidget {
  final CampusResource resource;

  const ResourceBookingScreen({required this.resource});

  @override
  _ResourceBookingScreenState createState() => _ResourceBookingScreenState();
}

class _ResourceBookingScreenState extends State<ResourceBookingScreen> {
  DateTime? selectedDate;
  String? selectedTimeSlot;
  final TextEditingController _purposeController = TextEditingController();
  final FirestoreService _firestoreService = FirestoreService();
  final AuthService _authService = AuthService();
  bool _isSubmitting = false;

  get Fluttertoast => null;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Book ${widget.resource.name}')),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.resource.name,
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    SizedBox(height: 8),
                    Text(widget.resource.description),
                  ],
                ),
              ),
            ),
            SizedBox(height: 24),
            Text('Select Date', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            SizedBox(height: 12),
            InkWell(
              onTap: () => _selectDate(context),
              child: Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey[300]!),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(Icons.calendar_today, color: Colors.indigo),
                    SizedBox(width: 12),
                    Text(
                      selectedDate != null
                          ? DateFormat('EEEE, MMMM d, y').format(selectedDate!)
                          : 'Tap to select date',
                      style: TextStyle(
                        color: selectedDate != null ? Colors.black : Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 24),
            Text('Select Time Slot', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: widget.resource.availableTimeSlots.map((slot) {
                final isSelected = selectedTimeSlot == slot;
                return ChoiceChip(
                  label: Text(slot),
                  selected: isSelected,
                  onSelected: selectedDate != null
                      ? (selected) => setState(() => selectedTimeSlot = selected ? slot : null)
                      : null,
                  selectedColor: Colors.indigo,
                  labelStyle: TextStyle(
                    color: isSelected ? Colors.white : Colors.black,
                  ),
                );
              }).toList(),
            ),
            SizedBox(height: 24),
            Text('Purpose of Booking', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            SizedBox(height: 12),
            TextField(
              controller: _purposeController,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: 'Briefly describe why you need this resource...',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                alignLabelWithHint: true,
              ),
            ),
            SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _canSubmit() ? _submitBooking : null,
                child: _isSubmitting
                    ? CircularProgressIndicator(color: Colors.white)
                    : Text('CONFIRM BOOKING'),
                style: ElevatedButton.styleFrom(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  bool _canSubmit() {
    return selectedDate != null &&
        selectedTimeSlot != null &&
        _purposeController.text.isNotEmpty &&
        !_isSubmitting;
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(Duration(days: 30)),
    );
    if (picked != null) {
      setState(() {
        selectedDate = picked;
        selectedTimeSlot = null;
      });
    }
  }

  Future<void> _submitBooking() async {
    setState(() => _isSubmitting = true);
    try {
      final booking = BookingModel(
        id: '',
        userId: _authService.currentUser!.uid,
        resourceName: widget.resource.name,
        bookingDate: selectedDate!,
        timeSlot: selectedTimeSlot!,
        purpose: _purposeController.text,
        createdAt: DateTime.now(),
      );

      await _firestoreService.createBooking(booking);
      Fluttertoast.showToast(msg: 'Booking request submitted!');
      Navigator.pop(context);
    } catch (e) {
      Fluttertoast.showToast(msg: 'Failed to submit booking');
    } finally {
      setState(() => _isSubmitting = false);
    }
  }

  @override
  void dispose() {
    _purposeController.dispose();
    super.dispose();
  }
}