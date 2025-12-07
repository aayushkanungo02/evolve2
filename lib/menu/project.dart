import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class ProjectScreen extends StatelessWidget {
  final List<Map<String, dynamic>> predefinedProjects = [
    {
      "name": "Swarm Robot",
      "team": "Swarm Robot",
      "start": "Dec, 2024",
      "end": "Jan, 2025",
    },
    {
      "name": "Hexapod",
      "team": "Hexapod",
      "start": "Feb 12, 2025",
      "end": "April 10, 2025",
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text("🚀 Ongoing Projects"),
        backgroundColor: Colors.greenAccent.shade700,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('projects').snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return Center(child: CircularProgressIndicator());
          }

          List<Map<String, dynamic>> firebaseProjects =
              snapshot.data!.docs.map((doc) {
                return {
                  "name": doc["name"] ?? "Unknown",
                  "team": doc["team"] ?? "Unknown",
                  "start": doc["start"] ?? "N/A",
                  "end": doc["end"] ?? "N/A",
                };
              }).toList();

          // Combine predefined and Firebase projects
          List<Map<String, dynamic>> allProjects = [
            ...predefinedProjects,
            ...firebaseProjects,
          ];

          return ListView.builder(
            itemCount: allProjects.length,
            itemBuilder: (context, index) {
              final project = allProjects[index];
              return Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 10,
                ),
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
                    padding: const EdgeInsets.all(10.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          project["name"]!,
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(height: 5),
                        Text(
                          "🛠 Team: ${project["team"]}",
                          style: TextStyle(color: Colors.white, fontSize: 16),
                        ),
                        SizedBox(height: 5),
                        Text(
                          "📅 Start: ${project["start"]}",
                          style: TextStyle(color: Colors.white, fontSize: 14),
                        ),
                        Text(
                          "⏳ End: ${project["end"]}",
                          style: TextStyle(color: Colors.white, fontSize: 14),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddProjectDialog(context),
        backgroundColor: Colors.greenAccent.shade700,
        child: Icon(Icons.add, color: Colors.black),
      ),
    );
  }

  void _showAddProjectDialog(BuildContext context) {
    TextEditingController nameController = TextEditingController();
    TextEditingController teamController = TextEditingController();
    TextEditingController startController = TextEditingController();
    TextEditingController endController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text("Add New Project"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: InputDecoration(labelText: "Project Name"),
              ),
              TextField(
                controller: teamController,
                decoration: InputDecoration(labelText: "Team Name"),
              ),
              TextField(
                controller: startController,
                decoration: InputDecoration(labelText: "Start Date"),
              ),
              TextField(
                controller: endController,
                decoration: InputDecoration(labelText: "End Date"),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context), // Close dialog
              child: Text("Cancel"),
            ),
            TextButton(
              onPressed: () {
                if (nameController.text.isNotEmpty &&
                    teamController.text.isNotEmpty &&
                    startController.text.isNotEmpty &&
                    endController.text.isNotEmpty) {
                  FirebaseFirestore.instance.collection('projects').add({
                    "name": nameController.text,
                    "team": teamController.text,
                    "start": startController.text,
                    "end": endController.text,
                  });
                  Navigator.pop(context); // Close dialog after adding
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
