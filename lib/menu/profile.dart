import 'dart:convert';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProfileScreen extends StatefulWidget {
  @override
  _ProfileScreenState createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Uint8List? _imageBytes;
  String name = "Loading...";
  String scholarNumber = "N/A";
  String branch = "N/A";
  String email = "N/A";
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchUserData();
    _loadImage();
  }

  // 🔹 Fetch User Data from Firestore (Real-Time Updates)
  void _fetchUserData() async {
    String uid = FirebaseAuth.instance.currentUser?.uid ?? "";

    if (uid.isEmpty) {
      print("❌ User is not logged in!");
      setState(() {
        _isLoading = false;
      });
      return;
    }

    FirebaseFirestore.instance.collection("user").doc(uid).snapshots().listen((
      snapshot,
    ) {
      if (snapshot.exists) {
        setState(() {
          name = snapshot.data()?["name"] ?? "N/A";
          scholarNumber = snapshot.data()?["scholarNumber"] ?? "N/A";
          branch = snapshot.data()?["branch"] ?? "N/A";
          email = snapshot.data()?["email"] ?? "N/A";
          _isLoading = false;
        });
      } else {
        print("❌ No user data found in Firestore!");
        setState(() {
          _isLoading = false;
        });
      }
    });
  }

  // 🔹 Load Image from SharedPreferences
  Future<void> _loadImage() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? base64Image = prefs.getString('profile_image');
    if (base64Image != null) {
      setState(() {
        _imageBytes = base64Decode(base64Image);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text("Profile", style: TextStyle(color: Colors.greenAccent)),
        backgroundColor: Colors.black,
        elevation: 0,
        iconTheme: IconThemeData(color: Colors.greenAccent),
      ),
      body:
          _isLoading
              ? Center(
                child: CircularProgressIndicator(color: Colors.greenAccent),
              )
              : Padding(
                padding: EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // 🔹 Profile Image
                    GestureDetector(
                      onTap: _pickImage,
                      child: Stack(
                        children: [
                          CircleAvatar(
                            radius: 60,
                            backgroundColor: Colors.white24,
                            backgroundImage:
                                _imageBytes != null
                                    ? MemoryImage(_imageBytes!)
                                    : null,
                            child:
                                _imageBytes == null
                                    ? Icon(
                                      Icons.person,
                                      size: 60,
                                      color: Colors.white60,
                                    )
                                    : null,
                          ),
                          Positioned(
                            bottom: 5,
                            right: 5,
                            child: CircleAvatar(
                              backgroundColor: Colors.greenAccent,
                              radius: 15,
                              child: Icon(
                                Icons.camera_alt,
                                size: 18,
                                color: Colors.black,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: 20),

                    _profileDetail("Name", name),
                    _profileDetail("Scholar Number", scholarNumber),
                    _profileDetail("Branch", branch),
                    _profileDetail("Email", email),

                    Spacer(),

                    // 🔹 Edit Profile Button
                    ElevatedButton(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text("Profile has been Saved"),
                            backgroundColor: Colors.greenAccent,
                            duration: Duration(seconds: 2),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.greenAccent,
                        padding: EdgeInsets.symmetric(
                          horizontal: 40,
                          vertical: 12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: Text(
                        " Save Profile",
                        style: TextStyle(color: Colors.black, fontSize: 16),
                      ),
                    ),
                  ],
                ),
              ),
    );
  }

  // 🔹 Pick Image and Save as Base64 in SharedPreferences
  Future<void> _pickImage() async {
    final pickedFile = await ImagePicker().pickImage(
      source: ImageSource.gallery,
    );
    if (pickedFile == null) return;

    Uint8List bytes = await pickedFile.readAsBytes();
    String base64Image = base64Encode(bytes);

    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString('profile_image', base64Image);

    setState(() {
      _imageBytes = bytes;
    });
  }

  // 🔹 Profile Detail Widget
  Widget _profileDetail(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyle(color: Colors.white60, fontSize: 14)),
          SizedBox(height: 4),
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white12,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              value,
              style: TextStyle(color: Colors.white, fontSize: 16),
            ),
          ),
        ],
      ),
    );
  }
}
