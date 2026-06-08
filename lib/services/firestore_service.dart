import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/announcement_model.dart';
import '../models/event_model.dart';
import '../models/booking_model.dart';
import '../models/forum_model.dart';
import '../models/messages_model.dart';
import '../models/schedule_model.dart';
import '../models/user_model.dart';
import '../screens/messaging/new_conversation_screen.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ====================================================
  // ANNOUNCEMENTS
  // ====================================================
  Stream<List<AnnouncementModel>> getAnnouncements() {
    return _firestore
        .collection('announcements')
        .orderBy('postedAt', descending: true)
        .snapshots()
        .map((snapshot) =>
        snapshot.docs.map((doc) => AnnouncementModel.fromFirestore(doc)).toList());
  }

  // ====================================================
  // EVENTS
  // ====================================================
  Stream<List<EventModel>> getEvents() {
    return _firestore
        .collection('events')
        .where('startDate',
        isGreaterThan: DateTime.now().subtract(Duration(days: 1)))
        .orderBy('startDate')
        .snapshots()
        .map((snapshot) =>
        snapshot.docs.map((doc) => EventModel.fromFirestore(doc)).toList());
  }

  Future<void> rsvpToEvent(String eventId, String userId) async {
    await _firestore.collection('events').doc(eventId).update({
      'attendees': FieldValue.arrayUnion([userId])
    });
  }

  // ====================================================
  // RESOURCES
  // ====================================================
  Stream<List<CampusResource>> getResources() {
    return _firestore
        .collection('resources')
        .where('isAvailable', isEqualTo: true)
        .snapshots()
        .map((snapshot) =>
        snapshot.docs.map((doc) => CampusResource.fromFirestore(doc)).toList());
  }

  // ====================================================
  // BOOKINGS
  // ====================================================
  Future<void> createBooking(BookingModel booking) async {
    await _firestore.collection('bookings').add(booking.toMap());
  }

  Stream<List<BookingModel>> getUserBookings(String userId) {
    return _firestore
        .collection('bookings')
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) =>
        snapshot.docs.map((doc) => BookingModel.fromFirestore(doc)).toList());
  }

  // ====================================================
  // SCHEDULE
  // ====================================================
  Stream<List<ScheduleItem>> getUserSchedule(String userId) {
    return _firestore
        .collection('schedule')
        .where('userId', isEqualTo: userId)
        .orderBy('startTime')
        .snapshots()
        .map((snapshot) => snapshot.docs
        .map((doc) => ScheduleItem.fromMap(doc.data(), doc.id))
        .toList());
  }

  Stream<List<ScheduleItem>> getUpcomingSchedule(String userId, {int limit = 5}) {
    return _firestore
        .collection('schedule')
        .where('userId', isEqualTo: userId)
        .where('startTime',
        isGreaterThanOrEqualTo: Timestamp.fromDate(DateTime.now()))
        .orderBy('startTime')
        .limit(limit)
        .snapshots()
        .map((snapshot) =>
        snapshot.docs.map((doc) => ScheduleItem.fromMap(doc.data(), doc.id)).toList());
  }


  Future<void> addScheduleItem(ScheduleItem item) async {
    await _firestore.collection('schedule').add(item.toMap());
  }

  Future<void> updateScheduleItem(String id, Map<String, dynamic> data) async {
    await _firestore.collection('schedule').doc(id).update(data);
  }

  Future<void> deleteScheduleItem(String id) async {
    await _firestore.collection('schedule').doc(id).delete();
  }

  // ====================================================
  // FORUM
  // ====================================================
  Stream<List<ForumChannel>> getForumChannels({String? category}) {
    Query query = _firestore.collection('forumChannels').orderBy('name');
    if (category != null) {
      query = query.where('category', isEqualTo: category);
    }
    return query.snapshots().map((snapshot) =>
        snapshot.docs.map((doc) => ForumChannel.fromFirestore(doc)).toList());
  }

  Stream<List<ForumPost>> getChannelPosts(String channelId, {String sortBy = 'newest'}) {
    Query query = _firestore
        .collection('forumPosts')
        .where('channelId', isEqualTo: channelId)
        .where('moderationStatus', isEqualTo: 'approved');

    if (sortBy == 'newest') {
      query = query.orderBy('createdAt', descending: true);
    } else if (sortBy == 'popular') {
      query = query.orderBy('reactionCount', descending: true);
    }

    return query.snapshots().map((snapshot) =>
        snapshot.docs.map((doc) => ForumPost.fromFirestore(doc)).toList());
  }

  Future<void> createPost(ForumPost post) async {
    await _firestore.collection('forumPosts').add(post.toMap());
    await _firestore.collection('forumChannels').doc(post.channelId).update({
      'postCount': FieldValue.increment(1),
    });
  }

  Stream<List<ForumReply>> getPostReplies(String postId) {
    return _firestore
        .collection('forumReplies')
        .where('postId', isEqualTo: postId)
        .where('moderationStatus', isEqualTo: 'approved')
        .orderBy('createdAt')
        .snapshots()
        .map((snapshot) =>
        snapshot.docs.map((doc) => ForumReply.fromFirestore(doc)).toList());
  }

  Future<void> createReply(ForumReply reply) async {
    await _firestore.collection('forumReplies').add(reply.toMap());
    await _firestore.collection('forumPosts').doc(reply.postId).update({
      'replyCount': FieldValue.increment(1),
    });
  }

  Future<void> addReaction(String postId, String userId, String type) async {
    await _firestore
        .collection('forumPosts')
        .doc(postId)
        .collection('reactions')
        .doc(userId)
        .set({
      'type': type,
      'userId': userId,
      'timestamp': FieldValue.serverTimestamp(),
    });

    await _firestore.collection('forumPosts').doc(postId).update({
      'reactionCount': FieldValue.increment(1),
    });
  }

  // ====================================================
  // MESSAGING
  // ====================================================
  Stream<List<Conversation>> getUserConversations(String userId) {
    return _firestore
        .collection('conversations')
        .where('participantIds', arrayContains: userId)
        .orderBy('lastMessageTime', descending: true)
        .snapshots()
        .map((snapshot) =>
        snapshot.docs.map((doc) => Conversation.fromFirestore(doc)).toList());
  }

  Future<String> createConversation(
      List<String> participantIds,
      Map<String, String> names,
      Map<String, String?> avatars,
      ) async {
    final doc = await _firestore.collection('conversations').add({
      'participantIds': participantIds,
      'participantNames': names,
      'participantAvatars': avatars,
      'createdAt': FieldValue.serverTimestamp(),

      // Required defaults
      'lastMessageText': '',
      'lastMessageSenderId': '',
      'lastMessageTime': FieldValue.serverTimestamp(),
      'unreadCount': 0,
    });

    return doc.id;
  }

  Stream<List<Message>> getConversationMessages(String conversationId) {
    return _firestore
        .collection('messages')
        .where('conversationId', isEqualTo: conversationId)
        .orderBy('timestamp')
        .snapshots()
        .map((snapshot) =>
        snapshot.docs.map((doc) => Message.fromFirestore(doc)).toList());
  }

  Future<void> sendMessage(Message message) async {
    final batch = _firestore.batch();

    final msgRef = _firestore.collection('messages').doc();
    batch.set(msgRef, message.toMap());

    final convRef =
    _firestore.collection('conversations').doc(message.conversationId);

    batch.update(convRef, {
      'lastMessageText': message.content,
      'lastMessageSenderId': message.senderId,
      'lastMessageTime': Timestamp.fromDate(message.timestamp),
      'unreadCount': FieldValue.increment(1),
    });

    await batch.commit();
  }

  Future<void> markConversationAsRead(String conversationId) async {
    await _firestore.collection('conversations').doc(conversationId).update({
      'unreadCount': 0,
    });
  }

  // ====================================================
  // USERS
  // ====================================================
  Stream<List<UserModel>> getStaffUsers() {
    return _firestore
        .collection('users')
        .where('isStaff', isEqualTo: true)
        .snapshots()
        .map((snapshot) =>
        snapshot.docs.map((doc) => UserModel.fromFirestore(doc)).toList());
  }

  Future<Conversation> getConversation(String id) async {
    final doc = await _firestore.collection('conversations').doc(id).get();
    return Conversation.fromFirestore(doc);
  }
}