import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class AnnualFestScreen extends StatefulWidget {
  @override
  _AnnualFestScreenState createState() => _AnnualFestScreenState();
}

class _AnnualFestScreenState extends State<AnnualFestScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Function to Add New Fest with Default Tasks
  Future<void> _addFest() async {
    TextEditingController festNameController = TextEditingController();
    TextEditingController dateController = TextEditingController();
    TextEditingController venueController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.black,
          title: Text(
            "➕ Add New Fest",
            style: TextStyle(color: Colors.greenAccent),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _customTextField("Fest Name", festNameController),
              _customTextField("Date (e.g. April 15-17, 2025)", dateController),
              _customTextField("Venue", venueController),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text("Cancel", style: TextStyle(color: Colors.redAccent)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.greenAccent,
              ),
              onPressed: () async {
                if (festNameController.text.isNotEmpty &&
                    dateController.text.isNotEmpty &&
                    venueController.text.isNotEmpty) {
                  DocumentReference festRef = await _firestore
                      .collection('fests')
                      .add({
                        'name': festNameController.text,
                        'date': dateController.text,
                        'venue': venueController.text,
                      });

                  List<Map<String, String>> defaultTasks = [
                    {"task": "Finalize Sponsors", "status": "Pending"},
                    {"task": "Arrange Guest Speaker", "status": "Pending"},
                    {"task": "Setup Stalls & Booths", "status": "In Progress"},
                    {"task": "Promotional Campaign", "status": "Pending"},
                    {"task": "Escorting Arrangements", "status": "In Progress"},
                  ];

                  for (var task in defaultTasks) {
                    await festRef.collection('tasks').add(task);
                  }

                  Navigator.pop(context);
                }
              },
              child: Text("Add", style: TextStyle(color: Colors.black)),
            ),
          ],
        );
      },
    );
  }

  /// Function to Update Task Status
  void _updateTaskStatus(String festId, String taskId, String newStatus) {
    _firestore
        .collection('fests')
        .doc(festId)
        .collection('tasks')
        .doc(taskId)
        .update({'status': newStatus});
  }

  /// UI Widget for Input Fields
  Widget _customTextField(String hint, TextEditingController controller) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 5),
      child: TextField(
        controller: controller,
        style: TextStyle(color: Colors.white),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(color: Colors.grey),
          enabledBorder: OutlineInputBorder(
            borderSide: BorderSide(color: Colors.greenAccent),
          ),
          focusedBorder: OutlineInputBorder(
            borderSide: BorderSide(color: Colors.white),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text(
          "🎉 Annual Fests",
          style: TextStyle(color: Colors.greenAccent),
        ),
        backgroundColor: Colors.black,
        centerTitle: true,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: _firestore.collection('fests').snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData)
            return Center(child: CircularProgressIndicator());

          var fests = snapshot.data!.docs;

          return ListView.builder(
            itemCount: fests.length,
            itemBuilder: (context, index) {
              var fest = fests[index];
              return ExpansionTile(
                title: Text(
                  fest['name'],
                  style: TextStyle(color: Colors.greenAccent, fontSize: 20),
                ),
                subtitle: Text(
                  "${fest['date']} | ${fest['venue']}",
                  style: TextStyle(color: Colors.white),
                ),
                children: [
                  StreamBuilder<QuerySnapshot>(
                    stream: fest.reference.collection('tasks').snapshots(),
                    builder: (context, taskSnapshot) {
                      if (!taskSnapshot.hasData)
                        return CircularProgressIndicator();

                      var tasks = taskSnapshot.data!.docs;

                      return Column(
                        children:
                            tasks.map((task) {
                              return ListTile(
                                title: Text(
                                  task['task'],
                                  style: TextStyle(color: Colors.white),
                                ),
                                trailing: DropdownButton<String>(
                                  value: task['status'],
                                  dropdownColor: Colors.black,
                                  style: TextStyle(color: Colors.greenAccent),
                                  items:
                                      ["Pending", "In Progress", "Completed"]
                                          .map(
                                            (status) => DropdownMenuItem(
                                              child: Text(status),
                                              value: status,
                                            ),
                                          )
                                          .toList(),
                                  onChanged: (newStatus) {
                                    if (newStatus != null) {
                                      _updateTaskStatus(
                                        fest.id,
                                        task.id,
                                        newStatus,
                                      );
                                    }
                                  },
                                ),
                              );
                            }).toList(),
                      );
                    },
                  ),
                ],
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addFest,
        backgroundColor: Colors.greenAccent,
        child: Icon(Icons.add, color: Colors.black),
      ),
    );
  }
}
