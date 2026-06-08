import 'package:flutter/material.dart';

class DashboardHome extends StatelessWidget {
  const DashboardHome({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Campus Connect")),

      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            // TOP SECTION
            const Text(
              "Welcome!",
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 20),

            // ANNOUNCEMENTS CARD
            GestureDetector(
              onTap: () => Navigator.pushNamed(context, "/announcements"),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.campaign, size: 32, color: Colors.blue),
                    SizedBox(width: 15),
                    Text("View Latest Announcements",
                        style: TextStyle(fontSize: 18)),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // EVENTS CARD
            GestureDetector(
              onTap: () => Navigator.pushNamed(context, "/events"),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.green.shade50,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.event, size: 32, color: Colors.green),
                    SizedBox(width: 15),
                    Text("Upcoming Campus Events",
                        style: TextStyle(fontSize: 18)),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // BOOKING CARD
            GestureDetector(
              onTap: () => Navigator.pushNamed(context, "/booking"),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.orange.shade50,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.book_online, size: 32, color: Colors.orange),
                    SizedBox(width: 15),
                    Text("Book a Facility", style: TextStyle(fontSize: 18)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}