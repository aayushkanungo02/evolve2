import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class InventoryScreen extends StatefulWidget {
  @override
  _InventoryScreenState createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  void _addNewItem(String name, int quantity, String category) {
    FirebaseFirestore.instance.collection('inventory').add({
      'name': name,
      'quantity': quantity,
      'category': category,
    });
  }

  void _showAddItemDialog() {
    TextEditingController nameController = TextEditingController();
    TextEditingController quantityController = TextEditingController();
    String category = "Electronics";

    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            backgroundColor: Colors.black,
            title: Text(
              "➕ Add New Item",
              style: TextStyle(color: Colors.greenAccent),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: InputDecoration(
                    labelText: "Item Name",
                    labelStyle: TextStyle(color: Colors.white),
                  ),
                  style: TextStyle(color: Colors.white),
                ),
                TextField(
                  controller: quantityController,
                  decoration: InputDecoration(
                    labelText: "Quantity",
                    labelStyle: TextStyle(color: Colors.white),
                  ),
                  keyboardType: TextInputType.number,
                  style: TextStyle(color: Colors.white),
                ),
                DropdownButton<String>(
                  dropdownColor: Colors.black,
                  value: category,
                  items:
                      ["Electronics", "Furniture", "Stationery"].map((
                        String category,
                      ) {
                        return DropdownMenuItem<String>(
                          value: category,
                          child: Text(
                            category,
                            style: TextStyle(color: Colors.white),
                          ),
                        );
                      }).toList(),
                  onChanged: (newValue) {
                    setState(() {
                      category = newValue!;
                    });
                  },
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text("Cancel", style: TextStyle(color: Colors.white)),
              ),
              ElevatedButton(
                onPressed: () {
                  if (nameController.text.isNotEmpty &&
                      quantityController.text.isNotEmpty) {
                    _addNewItem(
                      nameController.text,
                      int.parse(quantityController.text),
                      category,
                    );
                    Navigator.pop(context);
                  }
                },
                child: Text("Add"),
              ),
            ],
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text(
          "📦 Inventory",
          style: TextStyle(color: Colors.greenAccent),
        ),
        backgroundColor: Colors.black,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('inventory').snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return Center(child: CircularProgressIndicator());
          }

          // Get Firestore items
          List<Map<String, dynamic>> firebaseItems =
              snapshot.data!.docs.map((doc) {
                return {
                  "name": doc["name"] ?? "Unknown",
                  "quantity": doc["quantity"] ?? 0,
                  "category": doc["category"] ?? "Unknown",
                };
              }).toList();

          return ListView.builder(
            padding: EdgeInsets.all(12),
            itemCount: firebaseItems.length,
            itemBuilder: (context, index) {
              final item = firebaseItems[index];
              return Card(
                color: Colors.black,
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                  side: BorderSide(color: Colors.greenAccent),
                ),
                child: ListTile(
                  title: Text(
                    item["name"],
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: Text(
                    "🛒 Quantity: ${item["quantity"]}   📂 Category: ${item["category"]}",
                    style: TextStyle(color: Colors.white70),
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.greenAccent,
        onPressed: _showAddItemDialog,
        child: Icon(Icons.add, color: Colors.black),
      ),
    );
  }
}
