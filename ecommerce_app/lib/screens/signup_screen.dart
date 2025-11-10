import 'package:ecommerce_app/screens/login_screen.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart'; // 1. ADD THIS IMPORT
import 'package:ecommerce_app/main.dart'; // Import to use theme colors

// 1. Create a StatefulWidget
class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

// 2. This is the State class
class _SignUpScreenState extends State<SignUpScreen> {

  // 3. Create a GlobalKey for the Form
  final _formKey = GlobalKey<FormState>();


  bool _isLoading = false;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance; // 2. ADD THIS


  // 4. Create TextEditingControllers
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  // 5. Clean up controllers when the widget is removed
  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }



  Future<void> _signUp() async {
    // 1. This part is the same: validate the form
    if (!_formKey.currentState!.validate()) {
      return;
    }
    // 2. This is the same: set loading to true
    setState(() {
      _isLoading = true;
    });

    try {
      // 3. This is the same: create the user
      final UserCredential userCredential =
      await _auth.createUserWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );

      // 4. --- THIS IS THE NEW PART ---
      // After creating the user, save their info to Firestore
      if (userCredential.user != null) {
        // 5. Create a document in a 'users' collection
        //    We use the user's unique UID as the document ID
        await _firestore.collection('users').doc(userCredential.user!.uid).set({
          'email': _emailController.text.trim(),
          'role': 'user', // 6. Set the default role to 'user'
          'createdAt': FieldValue.serverTimestamp(), // For our records
        });
      }
      // 7. The AuthWrapper will handle navigation automatically
      // ...

    } on FirebaseAuthException catch (e) {
      // ... (your existing error handling)
    } finally {
      if(mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }




  @override
  Widget build(BuildContext context) {
    // --- AESTHETIC CHANGE ---
    // Get screen size for layout
    final screenHeight = MediaQuery.of(context).size.height;
    // --- END OF CHANGE ---

    // 1. A Scaffold provides the basic screen structure
    return Scaffold(

      // 2. SingleChildScrollView prevents the keyboard from
      //    causing a "pixel overflow" error
      body: Container( // <-- 1. ADDED THIS CONTAINER
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              kColumbiaBlue, // Lightest blue at the top
              kAppBackground, // Your neutral background in the middle
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            stops: [0.0, 0.7],
          ),
        ),
        child: SingleChildScrollView(
          // --- AESTHETIC CHANGE ---
          // We ensure the column takes at least the screen height
          // to center the content properly
          child: Container(
            constraints: BoxConstraints(
              minHeight: screenHeight - (AppBar().preferredSize.height + kToolbarHeight),
            ),
            child: Padding(
              // 3. Add padding around the form
              padding: const EdgeInsets.all(24.0), // <-- Changed from 16
              // 4. The Form widget acts as a container for our fields
              child: Form(
                key: _formKey, // 5. Assign our key to the Form
                // 6. A Column arranges its children vertically
                child: Column(
                  // 7. Center the contents of the column
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // --- AESTHETIC CHANGE (ADDED LOGO) ---
                    Image.asset(
                      'assets/images/logo_image.png',
                      height: 120, // Set a professional height
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Create your account',
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        color: kPrimaryText,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Get started with your new account',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: kPrimaryText.withOpacity(0.7),
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 32),
                    // --- END OF CHANGE ---

                    // 2. The Email Text Field
                    TextFormField(
                      controller: _emailController, // 3. Link the controller
                      decoration: InputDecoration(
                        labelText: 'Email',
                        // --- MANUALLY ADDED COLORS ---
                        labelStyle: TextStyle(color: kRuddyBlue.withOpacity(0.8)),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: Colors.grey[400]!),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: kDeepSkyBlue, width: 2.0),
                        ),
                        // --- END OF CHANGE ---
                      ),
                      keyboardType: TextInputType.emailAddress, // 5. Show '@' on keyboard
                      // 6. Validator function
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter your email';
                        }
                        if (!value.contains('@')) {
                          return 'Please enter a valid email';
                        }
                        return null; // 'null' means the input is valid
                      },
                    ),

                    // 7. A spacer
                    const SizedBox(height: 16),

                    // 8. The Password Text Field
                    TextFormField(
                      controller: _passwordController, // 9. Link the controller
                      obscureText: true, // 10. This hides the password
                      decoration: InputDecoration(
                        labelText: 'Password',
                        // --- MANUALLY ADDED COLORS ---
                        labelStyle: TextStyle(color: kRuddyBlue.withOpacity(0.8)),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: Colors.grey[400]!),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: kDeepSkyBlue, width: 2.0),
                        ),
                        // --- END OF CHANGE ---
                      ),
                      // 11. Validator function
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter your password';
                        }
                        if (value.length < 6) {
                          return 'Password must be at least 6 characters';
                        }
                        return null;
                      },
                    ),

                    // 1. A spacer
                    const SizedBox(height: 24), // <-- Changed from 20

                    // 2. The Login Button
                    ElevatedButton(
                      // --- MANUALLY ADDED COLORS ---
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size.fromHeight(50), // 3. Make it wide
                        backgroundColor: kDeepSkyBlue,
                        foregroundColor: Colors.white,
                      ),
                      // --- END OF CHANGE ---
                      // 4. onPressed is the click handler
                      onPressed: _signUp,

                      // 2. Show a spinner OR text
                      child: _isLoading
                          ? const CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      )
                          : const Text('Sign Up'),
                    ),


                    const SizedBox(height: 16), // <-- Changed from 10

                    TextButton(
                      // --- MANUALLY ADDED COLORS ---
                      style: TextButton.styleFrom(
                        foregroundColor: kDeepSkyBlue,
                      ),
                      // --- END OF CHANGE ---
                      onPressed: () {
                        // 3. Navigate BACK to the Login screen
                        Navigator.of(context).pushReplacement(
                          MaterialPageRoute(
                            builder: (context) => const LoginScreen(),
                          ),
                        );
                      },

                      child: const Text("Already have an account? Login"),

                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}