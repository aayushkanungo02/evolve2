import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class MeetTheDeveloperScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text(
          "💻 Meet the Developer",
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
        centerTitle: true,
        backgroundColor: Colors.black,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Developer Image
            CircleAvatar(
              radius: 60,
              backgroundColor: Colors.greenAccent,
              child: CircleAvatar(
                radius: 55,
                backgroundImage: AssetImage(
                  "assets/images/developer.jpg",
                ), // Change your image path
              ),
            ),
            SizedBox(height: 12),

            // Developer Name
            Text(
              "Aayush Kanungo",
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),

            // Role
            Text(
              "Flutter Developer | AI Enthusiast",
              style: TextStyle(fontSize: 16, color: Colors.greenAccent),
            ),
            SizedBox(height: 20),

            // About Me
            Card(
              color: Colors.black87,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 4,
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  "I am a passionate developer skilled in Flutter, AI/ML, and full-stack development. "
                  "With a vision to create impactful software, I love solving real-world problems with technology.",
                  style: TextStyle(fontSize: 14, color: Colors.white70),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
            SizedBox(height: 20),

            // Skills Section
            _buildSkillBar(context, "Flutter", 0.8),
            _buildSkillBar(context, "Dart", 0.75),
            _buildSkillBar(context, "AI/ML", 0.15),
            _buildSkillBar(context, "Full-Stack", 0.70),
            SizedBox(height: 20),

            // Social Links
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _socialButton(
                  FontAwesomeIcons.github,
                  "https://github.com/aayushkanungo02",
                ),
                SizedBox(width: 15),
                _socialButton(
                  FontAwesomeIcons.linkedin,
                  "https://linkedin.com/in/aayush-kanungo-225774289",
                ),
                SizedBox(width: 15),
                _socialButton(
                  FontAwesomeIcons.instagram,
                  "https://www.instagram.com/aayush_kanungo02",
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSkillBar(BuildContext context, String skill, double level) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(skill, style: TextStyle(color: Colors.white, fontSize: 16)),
          SizedBox(height: 4),
          Stack(
            children: [
              Container(
                width: double.infinity,
                height: 8,
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(5),
                ),
              ),
              AnimatedContainer(
                duration: Duration(seconds: 2),
                width: MediaQuery.of(context).size.width * level, // ✅ FIXED
                height: 8,
                decoration: BoxDecoration(
                  color: Colors.greenAccent,
                  borderRadius: BorderRadius.circular(5),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Social Media Buttons
  Widget _socialButton(IconData icon, String url) {
    return GestureDetector(
      onTap: () {
        // You can use url_launcher package to open links
      },
      child: Container(
        padding: EdgeInsets.all(12),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white12,
        ),
        child: Icon(icon, color: Colors.greenAccent, size: 24),
      ),
    );
  }
}
