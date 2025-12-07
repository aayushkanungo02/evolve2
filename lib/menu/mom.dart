import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class MoMScreen extends StatelessWidget {
  final List<Map<String, dynamic>> predefinedMoMs = [
    {
      "title": "🚀 Technofest",
      "date": "March 27, 2025",
      "time": "10:00 PM - 11:30 PM",
      "summary": "Discussion about the plan of the Technosearch.",
    },
    {
      "title": "💰 Sponsorship & Test Case",
      "date": "March 24, 2025",
      "time": "9:00 PM - 10:30 PM",
      "summary":
          "Discussion about sponsorship and the test case study problem.",
    },
    {
      "title": "💡 Project",
      "date": "March 20, 2025",
      "time": "5:00 PM - 6:30 PM",
      "summary": "Discussion about the ongoing and completed projects.",
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text("📜 Minutes of Meeting"),
        backgroundColor: Colors.greenAccent.shade700,
        centerTitle: true,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('mom').snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return Center(child: CircularProgressIndicator());
          }

          List<Map<String, dynamic>> firebaseMoMs =
              snapshot.data!.docs.map((doc) {
                return {
                  "title": doc["title"] ?? "Unknown",
                  "date": doc["date"] ?? "Unknown",
                  "time": doc["time"] ?? "Unknown",
                  "summary": doc["summary"] ?? "Unknown",
                };
              }).toList();

          // Combine predefined and Firebase MoMs
          List<Map<String, dynamic>> allMoMs = [
            ...predefinedMoMs,
            ...firebaseMoMs,
          ];

          return ListView.builder(
            itemCount: allMoMs.length,
            itemBuilder: (context, index) {
              final mom = allMoMs[index];
              return Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 10,
                ),
                child: GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => MomDetailScreen(mom),
                      ),
                    );
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.greenAccent.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(color: Colors.greenAccent, width: 2),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.greenAccent.withOpacity(0.3),
                          blurRadius: 8,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            mom["title"]!,
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.greenAccent,
                            ),
                          ),
                          SizedBox(height: 5),
                          Text(
                            "📅 ${mom["date"]}  ⏰ ${mom["time"]}",
                            style: TextStyle(color: Colors.white, fontSize: 14),
                          ),
                          SizedBox(height: 5),
                          Text(
                            mom["summary"]!,
                            style: TextStyle(color: Colors.white, fontSize: 14),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddMoMDialog(context),
        backgroundColor: Colors.greenAccent.shade700,
        child: Icon(Icons.add, color: Colors.black),
      ),
    );
  }

  void _showAddMoMDialog(BuildContext context) {
    TextEditingController titleController = TextEditingController();
    TextEditingController dateController = TextEditingController();
    TextEditingController timeController = TextEditingController();
    TextEditingController summaryController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text("Add New MoM"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                decoration: InputDecoration(labelText: "Title"),
              ),
              TextField(
                controller: dateController,
                decoration: InputDecoration(labelText: "Date"),
              ),
              TextField(
                controller: timeController,
                decoration: InputDecoration(labelText: "Time"),
              ),
              TextField(
                controller: summaryController,
                decoration: InputDecoration(labelText: "Summary"),
                maxLines: 3,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text("Cancel"),
            ),
            TextButton(
              onPressed: () {
                if (titleController.text.isNotEmpty &&
                    dateController.text.isNotEmpty &&
                    timeController.text.isNotEmpty &&
                    summaryController.text.isNotEmpty) {
                  FirebaseFirestore.instance.collection('mom').add({
                    "title": titleController.text,
                    "date": dateController.text,
                    "time": timeController.text,
                    "summary": summaryController.text,
                  });
                  Navigator.pop(context);
                }
              },
              child: Text("Add"),
            ),
          ],
        );
      },
    );
  }
}

class MomDetailScreen extends StatelessWidget {
  final Map<String, dynamic> mom;

  MomDetailScreen(this.mom);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text("📜 MoM Details"),
        backgroundColor: Colors.greenAccent.shade700,
      ),
      body: Padding(
        padding: const EdgeInsets.all(15.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              mom["title"]!,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.greenAccent,
              ),
            ),
            SizedBox(height: 10),
            Text(
              "📅 Date: ${mom["date"]}",
              style: TextStyle(color: Colors.white, fontSize: 16),
            ),
            Text(
              "⏰ Time: ${mom["time"]}",
              style: TextStyle(color: Colors.white, fontSize: 16),
            ),
            SizedBox(height: 20),
            Text(
              "📌 Key Points:",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.greenAccent,
              ),
            ),
            SizedBox(height: 10),
            Text(
              mom["summary"]!,
              style: TextStyle(color: Colors.white, fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }
}
