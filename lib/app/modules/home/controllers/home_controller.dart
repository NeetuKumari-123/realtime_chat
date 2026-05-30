import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../services/notification_service.dart';
import '../../../services/presence_service.dart';

class HomeController extends GetxController {
  final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  final PresenceService _presenceService =
      PresenceService();

  final searchController =
      TextEditingController();

  final currentUid =
      FirebaseAuth.instance.currentUser!.uid;

  RxList<QueryDocumentSnapshot<Map<String, dynamic>>>
      users =
      <QueryDocumentSnapshot<
          Map<String, dynamic>>>[]
          .obs;

  RxList<QueryDocumentSnapshot<Map<String, dynamic>>>
      filteredUsers =
      <QueryDocumentSnapshot<
          Map<String, dynamic>>>[]
          .obs;

  final isSearching = false.obs;

  final currentOpenRoomId = ''.obs;

  StreamSubscription? _chatSubscription;

  bool _firstLoad = true;

  @override
  void onInit() {
    super.onInit();

    _presenceService.initialize();

    getUsers();

    searchController.addListener(
      searchUsers,
    );

    listenForMessages();
  }

  void listenForMessages() {


    _chatSubscription = FirebaseFirestore
        .instance
        .collectionGroup('messages')
        .snapshots()
        .listen(
      (snapshot) async {
        if (_firstLoad) {
          _firstLoad = false;
          return;
        }

        for (final change
            in snapshot.docChanges) {
          if (change.type !=
              DocumentChangeType.added) {
            continue;
          }

          final data =
              change.doc.data();

          if (data == null) {
            continue;
          }

          final senderId =
              data['senderId']
                      ?.toString() ??
                  '';

          final senderName =
              data['senderName']
                      ?.toString() ??
                  'New Message';

          final message =
              data['text']
                      ?.toString() ??
                  '';

          if (senderId ==
              currentUid) {
            continue;
          }

          final roomId = change
              .doc
              .reference
              .parent
              .parent
              ?.id;

          if (roomId ==
              currentOpenRoomId.value) {
            continue;
          }

          try {
            await NotificationService
                .showNotification(
              title: senderName,
              body: message,
            );
          } catch (e) {
            print(
              "NOTIFICATION ERROR => $e",
            );
          }
        }
      },
      onError: (e) {
        print(
          "LISTENER ERROR => $e",
        );
      },
    );
  }

  void toggleSearch() {
    isSearching.toggle();

    if (!isSearching.value) {
      searchController.clear();
      searchUsers();
    }
  }

  void getUsers() {
    _firestore
        .collection('users')
        .snapshots()
        .listen((snapshot) {
      final data =
          snapshot.docs.where((user) {
        return user.id != currentUid;
      }).toList();

      users.value = data;
      filteredUsers.value = data;
    });
  }

  void searchUsers() {
    final query =
        searchController.text
            .toLowerCase()
            .trim();

    if (query.isEmpty) {
      filteredUsers.value = users;
      return;
    }

    filteredUsers.value =
        users.where((user) {
      final data = user.data();

      final name =
          (data['name'] ?? '')
              .toString()
              .toLowerCase();

      final email =
          (data['email'] ?? '')
              .toString()
              .toLowerCase();

      return name.contains(query) ||
          email.contains(query);
    }).toList();
  }

  Future<void> openChat(
    Map<String, dynamic> receiver,
  ) async {
    final receiverUid =
        receiver['uid'];

    final ids = [
      currentUid,
      receiverUid,
    ]..sort();

    final roomId = ids.join("_");

    currentOpenRoomId.value =
        roomId;

    await FirebaseFirestore.instance
        .collection('chat_rooms')
        .doc(roomId)
        .set({
      'participants': ids,
      'createdAt':
          FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    Get.toNamed(
      '/chat',
      arguments: {
        'roomId': roomId,
        'receiver': receiver,
      },
    );
  }

  Future<void> logout() async {
    _presenceService.setOffline();

    await FirebaseAuth.instance
        .signOut();

    Get.offAllNamed('/auth');
  }

  @override
  void onClose() {
    _chatSubscription?.cancel();

    searchController.dispose();

    super.onClose();
  }
}