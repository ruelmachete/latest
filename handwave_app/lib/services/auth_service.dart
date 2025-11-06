import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../models/user_profile.dart';

class AuthService {
  final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: ['email', 'profile'], // Request email and profile scopes
  );

  // SIGN IN WITH GOOGLE
  Future<UserProfile?> signInWithGoogle() async {
    try {
      final GoogleSignInAccount? account = await _googleSignIn.signIn();
      if (account == null) return null; // User cancelled

      return UserProfile(
        id: account.id,
        name: account.displayName ?? 'No Name',
        email: account.email,
        photoUrl: account.photoUrl ?? '',
      );
    } catch (e) {
      print("--- GOOGLE SIGN-IN DETAILED ERROR ---");
      print(e.toString());
      print("-------------------------------------");
      return null;
    }
  }

  // SIGN IN WITH FACEBOOK
  Future<UserProfile?> signInWithFacebook() async {
    try {
      final LoginResult result = await FacebookAuth.instance.login(
        permissions: ['public_profile', 'email'], // Request permissions
      );

      if (result.status == LoginStatus.success) {
        final userData = await FacebookAuth.instance.getUserData();
        return UserProfile(
          id: userData['id'],
          name: userData['name'],
          email: userData['email'],
          photoUrl: userData['picture']['data']['url'],
        );
      }
      return null; // User cancelled or failed
    } catch (e) {
      print("Facebook Sign-In Error: $e");
      return null;
    }
  }

  /// SIMULATED: This function would send the user profile to your backend.
  Future<bool> sendProfileToBackend(UserProfile userProfile) async {
    // This is a placeholder for your real backend endpoint
    final url = Uri.parse('https://jsonplaceholder.typicode.com/posts');
    try {
      print("Sending profile to backend for user: ${userProfile.name}");
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'userId': userProfile.id,
          'name': userProfile.name,
          'email': userProfile.email,
          'provider': 'google_or_facebook',
        }),
      );

      // A real backend would return a success status and a session token.
      // We simulate success if the HTTP status is 201 (Created).
      if (response.statusCode == 201) {
        print("Backend login successful.");
        return true;
      } else {
        print("Backend login failed. Status: ${response.statusCode}");
        return false;
      }
    } catch (e) {
      print("Error sending profile to backend: $e");
      return false;
    }
  }
}
