import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/widgets.dart';

class PresenceService with WidgetsBindingObserver {
  final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  String get uid =>
      FirebaseAuth.instance.currentUser!.uid;

  void initialize() {
    WidgetsBinding.instance.addObserver(this);
    setOnline();
  }

  Future<void> setOnline() async {
    await _firestore
        .collection('users')
        .doc(uid)
        .update({
      'isOnline': true,
    });
  }

  Future<void> setOffline() async {
    await _firestore
        .collection('users')
        .doc(uid)
        .update({
      'isOnline': false,
      'lastSeen': FieldValue.serverTimestamp(),
    });
  }

  @override
  void didChangeAppLifecycleState(
    AppLifecycleState state,
  ) {
    if (state == AppLifecycleState.resumed) {
      setOnline();
    } else {
      setOffline();
    }
  }

  void disposePresence() {
    WidgetsBinding.instance.removeObserver(this);
  }
}