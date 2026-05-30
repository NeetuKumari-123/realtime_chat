import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class ChatviewController extends GetxController {
  final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  final TextEditingController messageController =
      TextEditingController();

  late final Map<String, dynamic> receiver;
  late final String roomId;

  final currentUid =
      FirebaseAuth.instance.currentUser!.uid;

  bool _isTypingSent = false;

  StreamSubscription? _messageSubscription;

  @override
  void onInit() {
    super.onInit();

    final args = Get.arguments;

    receiver = args['receiver'];
    roomId = args['roomId'];

    messageController.addListener(_handleTyping);

    markMessagesAsRead();
  }

  @override
  void onReady() {
    super.onReady();

    _messageSubscription = _firestore
        .collection('chat_rooms')
        .doc(roomId)
        .collection('messages')
        .snapshots()
        .listen((event) {
      markMessagesAsRead();
    });
  }

  Stream<QuerySnapshot<Map<String, dynamic>>>
      messagesStream() {
    return _firestore
        .collection('chat_rooms')
        .doc(roomId)
        .collection('messages')
        .orderBy('timestamp', descending: true)
        .snapshots();
  }

  Future<void> sendMessage() async {
    final text = messageController.text.trim();

    if (text.isEmpty) return;

    messageController.clear();

    _isTypingSent = false;

    await Future.wait([
      _firestore
          .collection('chat_rooms')
          .doc(roomId)
          .collection('messages')
          .add({
        'senderId': currentUid,
        'receiverId': receiver['uid'],
        'text': text,
        'timestamp': FieldValue.serverTimestamp(),
        'isRead': false,
        'readAt': null,
      }),

      _firestore
          .collection('chat_rooms')
          .doc(roomId)
          .set({
        'lastMessage': text,
        'lastMessageTime':
            FieldValue.serverTimestamp(),
        'typingUser': '',
      }, SetOptions(merge: true)),
    ]);
  }

  Future<void> markMessagesAsRead() async {
    final unreadMessages = await _firestore
        .collection('chat_rooms')
        .doc(roomId)
        .collection('messages')
        .where(
          'receiverId',
          isEqualTo: currentUid,
        )
        .where(
          'isRead',
          isEqualTo: false,
        )
        .get();

    if (unreadMessages.docs.isEmpty) {
      return;
    }

    final batch = _firestore.batch();

    for (final doc in unreadMessages.docs) {
      batch.update(doc.reference, {
        'isRead': true,
        'readAt':
            FieldValue.serverTimestamp(),
      });
    }

    await batch.commit();
  }

  void _handleTyping() {
    final text =
        messageController.text.trim();

    if (text.isNotEmpty &&
        !_isTypingSent) {
      _isTypingSent = true;
      updateTyping(true);
    }

    if (text.isEmpty &&
        _isTypingSent) {
      _isTypingSent = false;
      updateTyping(false);
    }
  }

  Future<void> updateTyping(
    bool typing,
  ) async {
    await _firestore
        .collection('chat_rooms')
        .doc(roomId)
        .set({
      'typingUser':
          typing ? currentUid : '',
    }, SetOptions(merge: true));
  }

  String formatLastSeen(
    DateTime date,
  ) {
    final now = DateTime.now();

    if (now.day == date.day &&
        now.month == date.month &&
        now.year == date.year) {
      return "Last seen today at ${DateFormat('hh:mm a').format(date)}";
    }

    return "Last seen ${DateFormat('dd MMM hh:mm a').format(date)}";
  }

  Stream<DocumentSnapshot<Map<String, dynamic>>>
      roomStream() {
    return _firestore
        .collection('chat_rooms')
        .doc(roomId)
        .snapshots();
  }

  Stream<DocumentSnapshot<Map<String, dynamic>>>
      receiverStream() {
    return _firestore
        .collection('users')
        .doc(receiver['uid'])
        .snapshots();
  }

  String getUserStatus(
    Map<String, dynamic>? roomData,
    Map<String, dynamic>? userData,
  ) {
    if (roomData == null) {
      return '';
    }

    final typingUser =
        roomData['typingUser'] ?? '';

    if (typingUser ==
        receiver['uid']) {
      return 'Typing...';
    }

    if (userData == null) {
      return 'Offline';
    }

    final isOnline =
        userData['isOnline'] ?? false;

    if (isOnline) {
      return 'Online';
    }

    final Timestamp? lastSeen =
        userData['lastSeen'];

    if (lastSeen == null) {
      return 'Offline';
    }

    return formatLastSeen(
      lastSeen.toDate(),
    );
  }

  Color getStatusColor(
    String status,
  ) {
    if (status == 'Online' ||
        status == 'Typing...') {
      return Colors.green;
    }

    return Colors.white70;
  }

  @override
  void onClose() {
    _messageSubscription?.cancel();

    messageController.removeListener(
      _handleTyping,
    );

    messageController.dispose();

    updateTyping(false);

    super.onClose();
  }
}