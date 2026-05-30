import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:realtime_chat_app/app/utils/common/styles/gradients.dart';
import 'package:realtime_chat_app/app/utils/consts/colors.dart';

import '../controllers/chatview_controller.dart';

class ChatviewView extends GetView<ChatviewController> {
  const ChatviewView({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: AppGradients.authBackground,
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          iconTheme: IconThemeData(color: AppColors.white),
        automaticallyImplyLeading: true,
          backgroundColor: Colors.transparent,
          elevation: 0,
          centerTitle: false,
          titleSpacing: 0,
          title: Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundImage:
                    controller.receiver['photoUrl'] != null &&
                            controller.receiver['photoUrl']
                                .toString()
                                .isNotEmpty
                        ? NetworkImage(
                            controller.receiver['photoUrl'],
                          )
                        : null,
                child:
                    controller.receiver['photoUrl'] == null ||
                            controller.receiver['photoUrl']
                                .toString()
                                .isEmpty
                        ? Text(
                            controller.receiver['name'][0]
                                .toUpperCase(),
                          )
                        : null,
              ),
              const SizedBox(width: 12),
              Expanded(
                child:Column(
  crossAxisAlignment:
      CrossAxisAlignment.start,
  children: [
    Text(
      controller.receiver['name'],
      style: const TextStyle(
        color: Colors.white,
        fontWeight: FontWeight.w600,
      ),
    ),

 StreamBuilder<DocumentSnapshot>(
  stream: FirebaseFirestore.instance
      .collection('chat_rooms')
      .doc(controller.roomId)
      .snapshots(),
  builder: (context, roomSnapshot) {

    if (!roomSnapshot.hasData) {
      return const SizedBox();
    }

    final room =
        roomSnapshot.data!.data()
            as Map<String, dynamic>?;

    final typingUser =
        room?['typingUser'] ?? '';

    if (typingUser ==
        controller.receiver['uid']) {
      return const Text(
        'Typing...',
        style: TextStyle(
          color: Colors.green,
          fontSize: 12,
        ),
      );
    }

    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance
          .collection('users')
          .doc(controller.receiver['uid'])
          .snapshots(),
      builder: (context, snapshot) {

        if (!snapshot.hasData) {
          return const SizedBox();
        }

        final data =
            snapshot.data!.data()
                as Map<String, dynamic>?;

        if (data == null) {
          return const SizedBox();
        }

        final isOnline =
            data['isOnline'] ?? false;

        if (isOnline) {
          return const Text(
            'Online',
            style: TextStyle(
              color: Colors.green,
              fontSize: 12,
            ),
          );
        }

        final Timestamp? lastSeen =
            data['lastSeen'];

        if (lastSeen == null) {
          return const Text(
            'Offline',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 12,
            ),
          );
        }

        return Text(
          controller.formatLastSeen(
            lastSeen.toDate(),
          ),
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 12,
          ),
        );
      },
    );
  },
)
  
  ],
)
              ),
            ],
          ),
        ),
        body: Column(
          children: [
            Expanded(
              child: StreamBuilder(
                stream: controller.messagesStream(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState ==
                      ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(),
                    );
                  }

                  if (!snapshot.hasData ||
                      snapshot.data!.docs.isEmpty) {
                    return const Center(
                      child: Text(
                        "Start chatting 👋",
                        style: TextStyle(
                          color: Colors.white70,
                        ),
                      ),
                    );
                  }

                  final messages = snapshot.data!.docs;

                  return ListView.builder(
                    reverse: true,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 16,
                    ),
                    itemCount: messages.length,
                    itemBuilder: (context, index) {
                      final data = messages[index].data();

                      final isMe =
                          data['senderId'] ==
                              FirebaseAuth
                                  .instance
                                  .currentUser!
                                  .uid;

                      return Align(
                        alignment: isMe
                            ? Alignment.centerRight
                            : Alignment.centerLeft,
                        child: Container(
                          constraints: BoxConstraints(
                            maxWidth:
                                MediaQuery.of(context)
                                        .size
                                        .width *
                                    .75,
                          ),
                          margin:
                              const EdgeInsets.symmetric(
                            vertical: 4,
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: isMe
                                ? Colors.white.withOpacity(
                                    0.15,
                                  )
                                : Colors.white.withOpacity(
                                    0.08,
                                  ),
                            borderRadius:
                                BorderRadius.only(
                              topLeft:
                                  const Radius.circular(
                                18,
                              ),
                              topRight:
                                  const Radius.circular(
                                18,
                              ),
                              bottomLeft:
                                  Radius.circular(
                                isMe ? 18 : 4,
                              ),
                              bottomRight:
                                  Radius.circular(
                                isMe ? 4 : 18,
                              ),
                            ),
                            border: Border.all(
                              color: Colors.white
                                  .withOpacity(
                                0.08,
                              ),
                            ),
                          ),
                         child: Column(
  crossAxisAlignment: CrossAxisAlignment.end,
  mainAxisSize: MainAxisSize.min,
  children: [
    Text(
      data['text'] ?? '',
      style: const TextStyle(
        color: AppColors.white,
        fontSize: 15,
      ),
    ),

    if (isMe)
      Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Icon(
          (data['isRead'] ?? false)
              ? Icons.done_all
              : Icons.done,
          size: 16,
          color: (data['isRead'] ?? false)
              ? Colors.blue
              : Colors.white70,
        ),
      ),
  ],
),
                        ),
                      );
                    },
                  );
                },
              ),
            ),

            /// INPUT BAR
            SafeArea(
              top: false,
              child: Container(
                padding: const EdgeInsets.fromLTRB(
                  12,
                  8,
                  12,
                  12,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding:
                            const EdgeInsets.symmetric(
                          horizontal: 16,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white
                              .withOpacity(0.08),
                          borderRadius:
                              BorderRadius.circular(
                            30,
                          ),
                          border: Border.all(
                            color: Colors.white
                                .withOpacity(0.08),
                          ),
                        ),
                        child: TextField(
                        maxLines: 4,
                        minLines: 1,
                          controller:
                              controller.messageController,
                          style: const TextStyle(
                            color: AppColors.white,
                          ),
                          decoration:
                              const InputDecoration(
                            border: InputBorder.none,
                            hintText:
                                "Type a message...",
                            hintStyle: TextStyle(
                              color:
                                  Colors.white70,
                            ),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(width: 10),

                    Container(
                      decoration:
                          const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white,
                      ),
                      child: IconButton(
                        onPressed:
                            controller.sendMessage,
                        icon: const Icon(
                          Icons.send_rounded,
                          color: Colors.black,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}