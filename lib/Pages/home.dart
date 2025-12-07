import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:evolve4/menu/competiton.dart';
import 'package:evolve4/menu/developer.dart';
import 'package:evolve4/menu/logout.dart';
import 'package:evolve4/menu/mom.dart';
import 'package:evolve4/menu/project.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../menu/achievement.dart';
import '../menu/fest.dart';
import '../menu/gallery.dart';
import '../menu/inventory.dart';
import '../menu/notification.dart';
import '../menu/profile.dart';
import '../menu/registerscreen.dart';
import '../menu/task.dart';
import 'home_screen.dart';

class HomePage extends StatefulWidget {
  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _currentIndex = 0;
  int _selectedIndex = 0;
  bool _isMenuOpen = false;
  String userName = "User";
  bool _isSearching = false;
  bool _hasNewNotification = false;

  TextEditingController _searchController = TextEditingController();
  List<String> filteredItems = [];
  List<String> menuItems = [
    "Projects",
    "MOM",
    "Achievements",
    "Competition",
    "Tasks",
    "Fest",
    "Gallery",
    "Inventory",
  ];
  final List<Widget> _screens = [
    HomePage(),
    ProfileScreen(),
    ProjectScreen(),
    MoMScreen(),
  ];

  final List<String> imagePaths = [
    'assets/images/image2.jpg',
    'assets/images/image3.jpg',
    'assets/images/image1.jpg',
  ];

  @override
  void initState() {
    super.initState();
    _fetchUserName();
    _startImageSlider();
    _checkUnreadNotifications();
  }

  Future<void> _fetchUserName() async {
    User? user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      DocumentSnapshot userDoc =
          await FirebaseFirestore.instance
              .collection("user")
              .doc(user.uid)
              .get();

      if (userDoc.exists && userDoc.data() != null) {
        setState(() {
          userName = userDoc["name"] ?? "User";
        });
      }
    }
  }

  void _checkUnreadNotifications() {
    User? user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      FirebaseFirestore.instance
          .collection('notification')
          .where('userId', isEqualTo: user.uid)
          .where('read', isEqualTo: false)
          .snapshots()
          .listen(
            (snapshot) {
              if (mounted) {
                // Ensure widget is still active
                setState(() {
                  _hasNewNotification = snapshot.docs.isNotEmpty;
                });
              }
            },
            onError: (error) {
              print("Error listening to notifications: $error");
            },
          );
    }
  }

  void _startImageSlider() {
    Timer.periodic(Duration(seconds: 3), (timer) {
      if (mounted) {
        setState(() {
          _currentIndex = (_currentIndex + 1) % imagePaths.length;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        title:
            _isSearching
                ? TextField(
                  controller: _searchController,
                  autofocus: true,
                  style: TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    hintText: "Search...",
                    hintStyle: TextStyle(color: Colors.white60),
                    border: InputBorder.none,
                  ),
                  onChanged: (query) {
                    setState(() {
                      filteredItems =
                          menuItems
                              .where(
                                (item) => item.toLowerCase().contains(
                                  query.toLowerCase(),
                                ),
                              )
                              .toList();
                    });
                  },
                )
                : Row(
                  children: [
                    FutureBuilder<DocumentSnapshot>(
                      future:
                          FirebaseFirestore.instance
                              .collection("user")
                              .doc(FirebaseAuth.instance.currentUser!.uid)
                              .get(),
                      builder: (context, snapshot) {
                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
                          return Text(
                            "Loading...",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w500,
                            ),
                          );
                        }
                        if (!snapshot.hasData || !snapshot.data!.exists) {
                          return Text(
                            "Hi, User!",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w500,
                            ),
                          );
                        }
                        String name = snapshot.data!.get("name") ?? "User";

                        return Text(
                          "Hi, $name!",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w500,
                          ),
                        );
                      },
                    ),
                    Spacer(),
                    IconButton(
                      icon: Icon(Icons.search, color: Colors.greenAccent),
                      onPressed: () {
                        setState(() {
                          _isSearching = true;
                          filteredItems = menuItems; // Reset search results
                        });
                      },
                    ),
                    SizedBox(width: 20),
                    Stack(
                      children: [
                        IconButton(
                          icon: Icon(
                            Icons.notifications,
                            color: Colors.greenAccent,
                          ),
                          onPressed: () {
                            setState(() {
                              _hasNewNotification = false;
                            });
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => NotificationScreen(),
                              ),
                            );
                            _markNotificationAsRead();
                          },
                        ),

                        IconButton(
                          icon: Icon(
                            Icons.keyboard_arrow_down_outlined,
                            color: Colors.red,
                          ),
                          onPressed: () {
                            _showRecruitingPopup();
                          },
                        ),

                        if (_hasNewNotification)
                          Positioned(
                            right: 8,
                            top: 8,
                            child: Container(
                              width: 10,
                              height: 10,
                              decoration: BoxDecoration(
                                color: Colors.red,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
        leading:
            _isSearching
                ? IconButton(
                  icon: Icon(Icons.arrow_back, color: Colors.greenAccent),
                  onPressed: () {
                    setState(() {
                      _isSearching = false;
                      _searchController.clear();
                      filteredItems = menuItems;
                    });
                  },
                )
                : IconButton(
                  icon: Icon(Icons.menu, color: Colors.greenAccent),
                  onPressed: () {
                    setState(() {
                      _isMenuOpen = !_isMenuOpen;
                    });
                  },
                ),
      ),

      body: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15),
            child: Column(
              children: [
                // EVOLVE Header with Gradient "EV"
                Padding(
                  padding: const EdgeInsets.all(10.0),
                  child: RichText(
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text: "EVolve",
                          style: TextStyle(
                            fontSize: 40, // Ensure text size is large enough
                            fontWeight: FontWeight.bold,
                            letterSpacing: 3,
                            foreground:
                                Paint()
                                  ..shader = LinearGradient(
                                    colors: [
                                      Colors
                                          .greenAccent, // Use full greenAccent
                                      Colors.white70,
                                    ],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ).createShader(
                                    Rect.fromLTWH(0, 0, 200, 50),
                                  ), // Increased width for better gradient spread
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Auto-Rotating Image Slider
                Container(
                  height: 180,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(15),
                    child: AnimatedSwitcher(
                      duration: Duration(seconds: 1),
                      child: Image.asset(
                        imagePaths[_currentIndex],
                        key: ValueKey<int>(_currentIndex),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ),

                SizedBox(height: 20),

                // Grid Menu
                Expanded(
                  child: GridView.count(
                    crossAxisCount: 3,
                    crossAxisSpacing: 20,
                    mainAxisSpacing: 20,
                    children:
                        (_isSearching ? filteredItems : menuItems)
                            .map(
                              (item) => GestureDetector(
                                onTap: () {
                                  if (item == "Projects") {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => ProjectScreen(),
                                      ),
                                    );
                                  } else if (item == "MOM") {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => MoMScreen(),
                                      ),
                                    );
                                  } else if (item == "Achievements") {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder:
                                            (context) => AchievementsScreen(),
                                      ),
                                    );
                                  } else if (item == "Tasks") {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => TaskScreen(),
                                      ),
                                    );
                                  } else if (item == "Fest") {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder:
                                            (context) => AnnualFestScreen(),
                                      ),
                                    );
                                  } else if (item == "Gallery") {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder:
                                            (context) => ImageGalleryScreen(),
                                      ),
                                    );
                                  } else if (item == "Competition") {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder:
                                            (context) => CompetitionsScreen(),
                                      ),
                                    );
                                  } else if (item == "Inventory") {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => InventoryScreen(),
                                      ),
                                    );
                                  }
                                },
                                child: _menuItem(
                                  _getIconForMenuItem(item),
                                  item,
                                ),
                              ),
                            )
                            .toList(),
                  ),
                ),
              ],
            ),
          ),

          // Pop-out Side Menu
          if (_isMenuOpen)
            Positioned(
              top: 0,
              left: 0,
              bottom: 0,
              child: AnimatedContainer(
                duration: Duration(milliseconds: 300),
                width: 250,
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.9),
                  borderRadius: BorderRadius.only(
                    topRight: Radius.circular(20),
                    bottomRight: Radius.circular(20),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.greenAccent.withOpacity(0.4),
                      blurRadius: 10,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 50),
                    _sideMenuItem(Icons.home, "Home", HomePage()),
                    _sideMenuItem(Icons.person, "Profile", ProfileScreen()),
                    _sideMenuItem(Icons.work, "Projects", ProjectScreen()),
                    _sideMenuItem(Icons.note, "MOM", MoMScreen()),
                    _sideMenuItem(
                      Icons.developer_mode,
                      "Meet the Developer",
                      MeetTheDeveloperScreen(),
                    ),
                    Spacer(),
                    _sideMenuItem(Icons.logout, "Logout", LogoutScreen()),
                  ],
                ),
              ),
            ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: Colors.black,
        selectedItemColor: Colors.greenAccent,
        unselectedItemColor: Colors.white60,
        type: BottomNavigationBarType.fixed,
        currentIndex: _selectedIndex, // Track the current active tab
        onTap: (index) {
          setState(() {
            _selectedIndex = index; // Update the selected tab
          });

          // Navigate based on index
          switch (index) {
            case 0:
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => HomeScreen()),
              );
              break;
            case 1:
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => ProfileScreen()),
              );
              break;
            case 2:
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => ProjectScreen()),
              );
              break;
            case 3:
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => MoMScreen()),
              );
              break;
          }
        },
        items: [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: "Profile"),
          BottomNavigationBarItem(icon: Icon(Icons.work), label: "Projects"),
          BottomNavigationBarItem(icon: Icon(Icons.event_note), label: "MOM"),
        ],
      ),
    );
  }

  Widget _menuItem(IconData icon, String label) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.black54,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.greenAccent.withOpacity(0.4),
            blurRadius: 10,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: Colors.greenAccent, size: 40),
          SizedBox(height: 8),
          Text(label, style: TextStyle(color: Colors.white, fontSize: 14)),
        ],
      ),
    );
  }

  Widget _sideMenuItem(IconData icon, String title, Widget? screen) {
    return ListTile(
      leading: Icon(icon, color: Colors.greenAccent),
      title: Text(title, style: TextStyle(color: Colors.white, fontSize: 16)),
      onTap: () {
        setState(() {
          _isMenuOpen = false;
        });
        if (screen != null) {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => screen),
          );
        }
      },
    );
  }

  IconData _getIconForMenuItem(String item) {
    switch (item) {
      case "Projects":
        return Icons.work;
      case "MOM":
        return Icons.note;
      case "Achievements":
        return Icons.star;
      case "Competition":
        return Icons.emoji_events;
      case "Tasks":
        return Icons.task;
      case "Fest":
        return Icons.celebration;
      case "Gallery":
        return Icons.photo;
      case "Inventory":
        return Icons.inventory;

      default:
        return Icons.help; // Default icon if not found
    }
  }

  void _markNotificationAsRead() async {
    User? user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      QuerySnapshot snapshot =
          await FirebaseFirestore.instance
              .collection('notification')
              .where('userId', isEqualTo: user.uid)
              .where('read', isEqualTo: false)
              .get();

      WriteBatch batch = FirebaseFirestore.instance.batch();

      for (var doc in snapshot.docs) {
        await doc.reference.update({'read': true});
      }
      await batch.commit();
      _checkUnreadNotifications();
    }
  }

  void _showRecruitingPopup() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Colors.black, // Set background color to black
          title: Text(
            'Recruiting',
            style: TextStyle(
              color: Colors.greenAccent, // Set title color to green
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Text(
            "We are currently recruiting! Click here to register.",
            style: TextStyle(
              color: Colors.white, // Set content color to white for contrast
            ),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(); // Close the dialog
                // Navigate to the Register Screen
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder:
                        (context) =>
                            RegistrationScreen(), // Replace with your registration screen
                  ),
                );
              },
              child: Text(
                "Register",
                style: TextStyle(
                  color: Colors.greenAccent, // Set text color to green
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
