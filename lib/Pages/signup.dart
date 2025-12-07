import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:evolve4/Pages/home.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class SignupScreen extends StatefulWidget {
  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  final TextEditingController nameController = TextEditingController();
  final TextEditingController scholarController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController branchController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();

  bool isLoading = false;
  Future<void> _signUp() async {
    if (passwordController.text != confirmPasswordController.text) {
      _showError("Password do not match");
      return;
    }
    setState(() => isLoading = true);

    try {
      UserCredential userCredential = await _auth
          .createUserWithEmailAndPassword(
            email: emailController.text.trim(),
            password: passwordController.text.trim(),
          );

      String uid = userCredential.user!.uid;
      await FirebaseFirestore.instance.collection("user").doc(uid).set({
        "name": nameController.text.trim(),
        "scholarNumber": scholarController.text.trim(),
        "email": emailController.text.trim(),
        "branch": branchController.text.trim(),
        "createdAt": FieldValue.serverTimestamp(),
      });

      _showSuccess();
      await Future.delayed(Duration(seconds: 2));
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => HomePage()),
      );
    } catch (e) {
      _showError(e.toString());
    }
    setState(() => isLoading = false);
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  void _showSuccess() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(Icons.check_circle, color: Colors.greenAccent),
            SizedBox(width: 10),
            Text("Registered Successfully!"),
          ],
        ),
        backgroundColor: Colors.black,
        duration: Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black, // Dark Background
      body: Center(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 30, vertical: 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Evolve Logo
              SizedBox(height: 10),

              // 🚀 Welcome Text
              Text(
                "🚀 Evolve:- The Interdisciplinary Club of NITB",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  foreground:
                      Paint()
                        ..shader = LinearGradient(
                          colors: [Colors.greenAccent, Colors.white],
                        ).createShader(
                          Rect.fromLTWH(0, 0, 200, 50),
                        ), // Gradient Text
                ),
              ),
              SizedBox(height: 30),

              // Input Fields
              _buildTextField(
                "Full Name",
                Icons.person,
                controller: nameController,
              ),
              _buildTextField(
                "Scholar Number",
                Icons.badge,
                controller: scholarController,
              ),
              _buildTextField(
                "Email ID",
                Icons.email,
                controller: emailController,
              ),
              _buildTextField(
                "Branch",
                Icons.school,
                controller: branchController,
              ),
              _buildTextField(
                "Password",
                Icons.lock,
                isPassword: true,
                controller: passwordController,
              ),
              _buildTextField(
                "Confirm Password",
                Icons.lock,
                isPassword: true,
                controller: confirmPasswordController,
              ),

              SizedBox(height: 20),

              isLoading
                  ? CircularProgressIndicator(color: Colors.greenAccent)
                  : ElevatedButton(
                    onPressed: _signUp,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.greenAccent,
                      padding: EdgeInsets.symmetric(
                        horizontal: 40,
                        vertical: 15,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),
                    child: Text(
                      "Sign Up",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                  ),

              SizedBox(height: 15),

              // Already have an account? Sign In
              GestureDetector(
                onTap: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (context) => HomePage()),
                  );
                },
                child: Text(
                  "Already have an account? Sign in",
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 16,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Custom Input Field Widget
  Widget _buildTextField(
    String hint,
    IconData icon, {
    bool isPassword = false,
    TextEditingController? controller,
  }) {
    return Padding(
      padding: EdgeInsets.only(bottom: 15),
      child: TextField(
        controller: controller,
        obscureText: isPassword,
        style: TextStyle(color: Colors.white),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(color: Colors.white70),
          prefixIcon: Icon(icon, color: Colors.greenAccent),
          filled: true,
          fillColor: Colors.white12,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(30),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }
}
