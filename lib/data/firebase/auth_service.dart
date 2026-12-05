import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  static Future<User?> registerUserWithEmailAndPassword(
    String email,
    String password,
    String displayName,
  ) async {
    // create new user
    UserCredential userCredential = await FirebaseAuth.instance
        .createUserWithEmailAndPassword(email: email, password: password);
    // set user display name
    await userCredential.user?.updateDisplayName(displayName);
    await userCredential.user?.sendEmailVerification();
    // return user
    return userCredential.user;
  }

  static Future<User?> signInWithEmailAndPassword(
    String email,
    String password,
  ) async {
    UserCredential userCredential = await FirebaseAuth.instance
        .signInWithEmailAndPassword(email: email, password: password);
    return userCredential.user;
  }

  static bool isUserLoggedIn() {
    return FirebaseAuth.instance.currentUser != null;
  }

  static String get userName => FirebaseAuth.instance.currentUser?.displayName??"";
  static String get email => FirebaseAuth.instance.currentUser?.email??"";

  static Future<void> logout()async{
    await FirebaseAuth.instance.signOut();
  }
}
