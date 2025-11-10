import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart'; // For formatting the date
import 'package:ecommerce_app/main.dart'; // <-- ADDED THIS

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final User? _user = FirebaseAuth.instance.currentUser;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // This function is called when the "Mark all as read" button is pressed
  Future<void> _markNotificationsAsRead() async {
    if (_user == null) return;

    final querySnapshot = await _firestore
        .collection('notifications')
        .where('userId', isEqualTo: _user!.uid)
        .where('isRead', isEqualTo: false)
        .get();

    final docs = querySnapshot.docs;
    final batch = _firestore.batch();

    for (var doc in docs) {
      batch.update(doc.reference, {'isRead': true});
    }
    await batch.commit();
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        // --- ADDED THIS "MARK ALL READ" BUTTON ---
        actions: [
          IconButton(
            icon: const Icon(Icons.mark_chat_read),
            tooltip: 'Mark all as read',
            onPressed: () {
              // Call the function when tapped
              _markNotificationsAsRead();
            },
          ),
        ],
        // --- END OF NEW CODE ---
      ),
      body: _user == null
          ? const Center(child: Text('Please log in.'))
          : StreamBuilder<QuerySnapshot>(
        // 5. Get ALL notifications for this user, newest first
        stream: _firestore
            .collection('notifications')
            .where('userId', isEqualTo: _user!.uid)
            .orderBy('createdAt', descending: true)
            .snapshots(),

        builder: (context, snapshot) {

          // --- THIS IS THE NEW LOGIC ---

          // 1. Handle errors first
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          // 2. Check if we have data.
          if (!snapshot.hasData) {
            // If we have NO data yet (first load), show the spinner.
            return const Center(
              child: CircularProgressIndicator(
                color: kPalatinateBlue,
              ),
            );
          }

          final docs = snapshot.data!.docs;

          // 3. If we get here, we have data.
          //    If the list is empty, show the "empty" message.
          if (docs.isEmpty) {
            return const Center(child: Text('You have no notifications.'));
          }

          // 4. If we have data AND the list is not empty, show it.
          //    Now, when you delete an item, the stream will send a new
          //    list. 'snapshot.hasData' will still be TRUE, so this
          //    ListView will just rebuild without showing the spinner.
          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final data = docs[index].data() as Map<String, dynamic>;
              final timestamp = (data['createdAt'] as Timestamp?);
              final formattedDate = timestamp != null
                  ? DateFormat('MM/dd/yy hh:mm a').format(timestamp.toDate())
                  : '';

              final bool isUnread = data['isRead'] == false;
              final String notificationId = docs[index].id;

              return ListTile(
                leading: isUnread
                    ? const Icon(Icons.circle, color: kPalatinateBlue, size: 12) // Use new theme color
                    : const Icon(Icons.circle_outlined, color: Colors.grey, size: 12),
                title: Text(
                  data['title'] ?? 'No Title',
                  style: TextStyle(
                    fontWeight: isUnread ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
                subtitle: Text(
                  '${data['body'] ?? ''}\n$formattedDate',
                ),
                isThreeLine: true,
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                  tooltip: 'Delete notification',
                  onPressed: () {
                    // This delete will still trigger the stream
                    // but the spinner won't show anymore.
                    _firestore
                        .collection('notifications')
                        .doc(notificationId)
                        .delete();
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}