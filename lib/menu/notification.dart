import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class NotificationScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    User? user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: Text("Notifications"),
        backgroundColor: Colors.black,
      ),

      backgroundColor: Colors.black,
      body: StreamBuilder<QuerySnapshot>(
        stream:
            FirebaseFirestore.instance
                .collection('notification')
                .where('userId', isEqualTo: user?.uid)
                .orderBy('timestamp', descending: true)
                .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return Center(
              child: Text(
                "No Notifications",
                style: TextStyle(color: Colors.white, fontSize: 16),
              ),
            );
          }

          var notifications = snapshot.data!.docs;

          return ListView.builder(
            itemCount: notifications.length,
            itemBuilder: (context, index) {
              var data = notifications[index].data() as Map<String, dynamic>;

              return ListTile(
                title: Text(
                  data['message'] ?? "No message",
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight:
                        data['read'] == true
                            ? FontWeight.normal
                            : FontWeight.bold,
                  ),
                ),
                subtitle: Text(
                  data.containsKey('timestamp') && data['timestamp'] != null
                      ? DateFormat(
                        'MMM d, yyyy hh:mm a',
                      ).format((data['timestamp'] as Timestamp).toDate())
                      : "Unknown Date",
                  style: TextStyle(color: Colors.white60),
                ),
                tileColor:
                    data['read'] == true
                        ? Colors.black45
                        : Colors.greenAccent.withOpacity(0.3),
              );
            },
          );
        },
      ),
    );
  }
}
