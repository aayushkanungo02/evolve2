import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class AchievementsScreen extends StatelessWidget {
  final FirebaseFirestore firestore = FirebaseFirestore.instance;
  final TextEditingController titleController = TextEditingController();
  final TextEditingController dateController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();

  // 🔹 Ensure Gujarat Robofest & Ohm Finalist exist in Firestore
  void _ensureInitialData() async {
    var collection = firestore.collection("achievements");
    var snapshot = await collection.get();

    if (snapshot.docs.isEmpty) {
      await collection.add({
        "title": "🏆 Gujarat Robofest Finalist",
        "date": "January 15, 2025",
        "description": "Finalist in the national-level hackathon.",
        "image": "assets/images/gujrat.png",
      });
      await collection.add({
        "title": "📜 Ohm Finalist",
        "date": "March 20, 2025",
        "description": "Finalist in the national-level hackathon.",
        "image": "assets/images/ohm.png",
      });
    }
  }

  void _addAchievement(BuildContext context) async {
    if (titleController.text.isEmpty ||
        dateController.text.isEmpty ||
        descriptionController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "Please fill all fields!",
            style: TextStyle(color: Colors.black),
          ),
          backgroundColor: Colors.greenAccent,
        ),
      );
      return;
    }

    await firestore.collection("achievements").add({
      "title": titleController.text,
      "date": dateController.text,
      "description": descriptionController.text,
      "image":
          "assets/images/default.jpg", // 🔹 Default image for new achievements
    });

    titleController.clear();
    dateController.clear();
    descriptionController.clear();

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    _ensureInitialData(); // Ensure default achievements exist

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text(
          "🏅 Achievements",
          style: TextStyle(
            foreground:
                Paint()
                  ..shader = LinearGradient(
                    colors: [Colors.greenAccent, Colors.white],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ).createShader(Rect.fromLTWH(0, 0, 200, 50)),
          ),
        ),
        backgroundColor: Colors.black,
        elevation: 0,
        centerTitle: true,
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.greenAccent,
        child: Icon(Icons.add, color: Colors.black),
        onPressed: () {
          showDialog(
            context: context,
            builder:
                (context) => AlertDialog(
                  backgroundColor: Colors.black,
                  title: Text(
                    "Add Achievement",
                    style: TextStyle(color: Colors.greenAccent),
                  ),
                  content: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextField(
                        controller: titleController,
                        style: TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          labelText: "Title",
                          labelStyle: TextStyle(color: Colors.greenAccent),
                        ),
                      ),
                      TextField(
                        controller: dateController,
                        style: TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          labelText: "Date",
                          labelStyle: TextStyle(color: Colors.greenAccent),
                        ),
                      ),
                      TextField(
                        controller: descriptionController,
                        style: TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          labelText: "Description",
                          labelStyle: TextStyle(color: Colors.greenAccent),
                        ),
                      ),
                    ],
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text(
                        "Cancel",
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                    ElevatedButton(
                      onPressed: () => _addAchievement(context),
                      child: Text("Add"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.greenAccent,
                        foregroundColor: Colors.black,
                      ),
                    ),
                  ],
                ),
          );
        },
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream:
            firestore
                .collection("achievements")
                .orderBy("date", descending: true)
                .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(
              child: CircularProgressIndicator(color: Colors.greenAccent),
            );
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return Center(
              child: Text(
                "No Achievements Yet!",
                style: TextStyle(color: Colors.white, fontSize: 18),
              ),
            );
          }
          var achievements = snapshot.data!.docs;

          return ListView.builder(
            itemCount: achievements.length,
            itemBuilder: (context, index) {
              var achievement =
                  achievements[index].data() as Map<String, dynamic>;
              return Container(
                margin: EdgeInsets.symmetric(vertical: 10, horizontal: 15),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.black.withOpacity(0.9),
                      Colors.greenAccent.withOpacity(0.2),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: Colors.greenAccent, width: 2),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.greenAccent.withOpacity(0.3),
                      blurRadius: 10,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(15),
                        bottomLeft: Radius.circular(15),
                      ),
                      child: Image.asset(
                        achievement["image"], // 🔹 Uses existing or default image
                        height: 100,
                        width: 100,
                        fit: BoxFit.cover,
                      ),
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              achievement["title"],
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Colors.greenAccent,
                              ),
                            ),
                            SizedBox(height: 5),
                            Text(
                              "📅 ${achievement["date"]}",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                              ),
                            ),
                            SizedBox(height: 5),
                            Text(
                              achievement["description"],
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
