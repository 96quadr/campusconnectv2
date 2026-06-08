import 'package:flutter/material.dart';
import 'package:flutter_speed_dial/flutter_speed_dial.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';
import '../../models/announcement_model.dart';
import '../../models/event_model.dart';
import '../../models/schedule_model.dart';
import '../../models/user_model.dart';
import '../announcements/announcements_screen.dart';
import '../announcements/create_announcement_screen.dart';
import '../events/events_screen.dart';
import '../events/create_event_screen.dart';
import '../booking/booking_screen.dart';
import '../booking/create_booking_screen.dart';
import '../admin_access_denied_screen.dart';
import '../schedule/schedule_screen.dart';

class DashboardScreen extends StatefulWidget {
  @override
  _DashboardScreenState createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final AuthService _authService = AuthService();
  final FirestoreService _firestoreService = FirestoreService();
  UserModel? currentUser;
  bool loadingUser = true;

  @override
  void initState() {
    super.initState();
    loadUser();
  }

  Future<void> loadUser() async {
    final user = await _authService.getUserData(_authService.currentUser!.uid);
    setState(() {
      currentUser = user;
      loadingUser = false;
    });
  }

  // Admin check using UserModel
  bool get isAdmin => currentUser?.canCreateContent ?? false;

  // Navigate with admin check
  void _navigateToCreateScreen(BuildContext context, Widget screen, String featureName) {
    if (isAdmin) {
      Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
    } else {
      Navigator.push(
          context,
          MaterialPageRoute(
              builder: (_) => AdminAccessDeniedScreen(feature: featureName)
          )
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final userName = currentUser?.fullName ?? 'Student';

    return Scaffold(
      appBar: AppBar(
        title: Text('Campus Connect'),
        actions: [
          IconButton(
            icon: Icon(Icons.notifications_outlined),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Notifications coming soon')),
              );
            },
          ),
          IconButton(
            icon: Icon(Icons.logout),
            onPressed: () => _authService.logout(),
          ),
        ],
      ),

      // FAB with Speed Dial Menu (Admin Only for creation)
      floatingActionButton: SpeedDial(
        icon: Icons.add,
        activeIcon: Icons.close,
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        activeBackgroundColor: Colors.red,
        activeForegroundColor: Colors.white,
        visible: true,
        curve: Curves.bounceIn,
        overlayColor: Colors.black,
        overlayOpacity: 0.5,
        spacing: 15,
        spaceBetweenChildren: 12,
        children: [
          SpeedDialChild(
            child: Icon(Icons.campaign),
            label: 'Announcement',
            labelStyle: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
            labelBackgroundColor: Colors.orange.shade100,
            backgroundColor: Colors.orange,
            foregroundColor: Colors.white,
            onTap: () => _navigateToCreateScreen(
                context,
                CreateAnnouncementScreen(),
                'announcements'
            ),
          ),
          SpeedDialChild(
            child: Icon(Icons.event),
            label: 'Event',
            labelStyle: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
            labelBackgroundColor: Colors.green.shade100,
            backgroundColor: Colors.green,
            foregroundColor: Colors.white,
            onTap: () => _navigateToCreateScreen(
                context,
                CreateEventScreen(),
                'events'
            ),
          ),
          SpeedDialChild(
            child: Icon(Icons.book_online),
            label: 'Booking',
            labelStyle: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
            labelBackgroundColor: Colors.teal.shade100,
            backgroundColor: Colors.teal,
            foregroundColor: Colors.white,
            onTap: () => _navigateToCreateScreen(
                context,
                CreateBookingScreen(),
                'bookings'
            ),
          ),
        ],
      ),

      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildWelcomeCard(userName),
            SizedBox(height: 24),
            _buildQuickActions(context),
            SizedBox(height: 24),
            _buildUpcomingSchedule(context),
            SizedBox(height: 24),
            _buildSectionTitle(
                context,
                'Latest Announcements',
                    () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => AnnouncementsScreen(
                          isAdmin: isAdmin,
                          currentUserId: _authService.currentUser?.uid,
                        )
                    )
                )
            ),
            _buildAnnouncementsPreview(),
            SizedBox(height: 24),
            _buildSectionTitle(
                context,
                'Upcoming Events',
                    () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => EventsScreen(
                          isAdmin: isAdmin,
                          currentUserId: _authService.currentUser?.uid,
                        )
                    )
                )
            ),
            _buildEventsPreview(),
          ],
        ),
      ),
    );
  }

  Widget _buildWelcomeCard(String userName) {
    return Card(
      color: Colors.indigo,
      child: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (loadingUser)
              Text(
                'Welcome Back!',
                style: TextStyle(color: Colors.white70, fontSize: 14),
              )
            else
              Text(
                'Welcome Back, $userName!',
                style: TextStyle(color: Colors.white70, fontSize: 14),
              ),
            SizedBox(height: 8),
            Text(
              'Stay connected with your campus community',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    return GridView.count(
      shrinkWrap: true,
      physics: NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      children: [
        _ActionCard(
          icon: Icons.schedule,
          title: 'Schedule',
          color: Colors.blue,
          onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) => ScheduleScreen(
                    currentUserId: _authService.currentUser?.uid,
                  )
              )
          ),
        ),
        _ActionCard(
          icon: Icons.announcement,
          title: 'Announcements',
          color: Colors.orange,
          onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) => AnnouncementsScreen(
                    isAdmin: isAdmin,
                    currentUserId: _authService.currentUser?.uid,
                  )
              )
          ),
        ),
        _ActionCard(
          icon: Icons.event,
          title: 'Events',
          color: Colors.green,
          onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) => EventsScreen(
                    isAdmin: isAdmin,
                    currentUserId: _authService.currentUser?.uid,
                  )
              )
          ),
        ),
        _ActionCard(
          icon: Icons.book_online,
          title: 'Book',
          color: Colors.teal,
          onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) => BookingScreen(
                    isAdmin: isAdmin,
                    currentUserId: _authService.currentUser?.uid,
                  )
              )
          ),
        ),
      ],
    );
  }

  Widget _buildUpcomingSchedule(BuildContext context) {
    final userId = _authService.currentUser!.uid;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
                'Today\'s Schedule',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)
            ),
            TextButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => ScheduleScreen(
                      currentUserId: _authService.currentUser?.uid,
                    )
                ),
              ),
              child: Text('View All'),
            ),
          ],
        ),
        SizedBox(height: 12),
        StreamBuilder<List<ScheduleItem>>(
          stream: _firestoreService.getUpcomingSchedule(userId, limit: 3),
          builder: (context, snapshot) {
            if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return Card(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Icon(Icons.event_available, color: Colors.grey),
                      SizedBox(width: 12),
                      Text(
                          'No upcoming events today',
                          style: TextStyle(color: Colors.grey)
                      ),
                    ],
                  ),
                ),
              );
            }

            return Column(
              children: snapshot.data!.map((item) => Card(
                margin: EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: Container(
                    width: 4,
                    color: item.typeColor,
                  ),
                  title: Text(
                      item.title,
                      style: TextStyle(fontWeight: FontWeight.w600)
                  ),
                  subtitle: Text(
                      '${DateFormat('HH:mm').format(item.startTime)}${item.venue != null ? ' • ${item.venue}' : ''}'
                  ),
                  trailing: Chip(
                    label: Text(
                        item.typeDisplay,
                        style: TextStyle(fontSize: 10)
                    ),
                    backgroundColor: item.typeColor.withAlpha((0.1 * 255).round()),
                  ),
                ),
              )).toList(),
            );
          },
        ),
      ],
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title, VoidCallback onSeeAll) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
            title,
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)
        ),
        TextButton(
            onPressed: onSeeAll,
            child: Text('See All')
        ),
      ],
    );
  }

  Widget _buildAnnouncementsPreview() {
    return StreamBuilder<List<AnnouncementModel>>(
      stream: _firestoreService.getAnnouncements(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return CircularProgressIndicator();
        final announcements = snapshot.data!.take(2).toList();

        return Column(
          children: announcements.map((a) => Card(
            margin: EdgeInsets.only(bottom: 8),
            child: ListTile(
              leading: Icon(
                  Icons.campaign,
                  color: a.isImportant ? Colors.red : Colors.indigo
              ),
              title: Text(
                  a.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis
              ),
              subtitle: Text(
                  a.category,
                  style: TextStyle(fontSize: 12)
              ),
              trailing: Text(DateFormat('MMM d').format(a.postedAt)),
            ),
          )).toList(),
        );
      },
    );
  }

  Widget _buildEventsPreview() {
    return StreamBuilder<List<EventModel>>(
      stream: _firestoreService.getEvents(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return CircularProgressIndicator();
        final events = snapshot.data!.take(2).toList();

        return Column(
          children: events.map((e) => Card(
            margin: EdgeInsets.only(bottom: 8),
            child: ListTile(
              leading: Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.indigo[50],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                        DateFormat('MMM').format(e.startDate),
                        style: TextStyle(fontSize: 12, color: Colors.indigo)
                    ),
                    Text(
                        DateFormat('d').format(e.startDate),
                        style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.indigo
                        )
                    ),
                  ],
                ),
              ),
              title: Text(
                  e.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis
              ),
              subtitle: Text(
                  e.location,
                  style: TextStyle(fontSize: 12)
              ),
            ),
          )).toList(),
        );
      },
    );
  }
}

class _ActionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final Color color;
  final VoidCallback onTap;

  const _ActionCard({
    required this.icon,
    required this.title,
    required this.color,
    required this.onTap
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withAlpha((0.1 * 255).round()),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
              color: color.withAlpha((0.3 * 255).round())
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 28),
            SizedBox(height: 8),
            Text(
              title,
              style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.w600,
                  fontSize: 12
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}