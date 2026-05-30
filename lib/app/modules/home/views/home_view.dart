import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:realtime_chat_app/app/modules/home/controllers/home_controller.dart';

import 'package:realtime_chat_app/app/utils/common/styles/gradients.dart';
import 'package:realtime_chat_app/app/utils/consts/colors.dart';

class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
 
    return Container(
        decoration: const BoxDecoration(
          gradient: AppGradients.authBackground,
        ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
appBar: AppBar(
  backgroundColor: Colors.transparent,
  elevation: 0,

  title: Obx(
    () => controller.isSearching.value
        ? TextField(
            controller: controller.searchController,
            autofocus: true,
            style: const TextStyle(
              color: AppColors.white,
            ),
            decoration: const InputDecoration(
              border: InputBorder.none,
              hintText: "Search user...",
              hintStyle: TextStyle(
                color: Colors.white70,
              ),
            ),
          )
        : const Text(
            "Chats",
            style: TextStyle(
              color: AppColors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
  ),

  actions: [
    Obx(
      () => IconButton(
        onPressed: controller.toggleSearch,
        icon: Icon(
          controller.isSearching.value
              ? Icons.close
              : Icons.search,
          color: AppColors.white,
        ),
      ),
    ),

    IconButton(
      onPressed: controller.logout,
      icon: const Icon(
        Iconsax.logout,
        color: AppColors.white,
      ),
    ),
  ],
),
  

        body:  Obx(
  () {
    if (controller.users.isEmpty) {
      return const Center(
        child: Text(
          "No Users Found",
          style: TextStyle(color: Colors.white),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: controller.filteredUsers.length,
      separatorBuilder: (_, __) =>
          const SizedBox(height: 12),
      itemBuilder: (_, index) {
        final user =  controller.filteredUsers[index].data();

        return ListTile(
         leading: (user['photoUrl'] != null &&
        user['photoUrl'].toString().isNotEmpty)
    ? CircleAvatar(
        backgroundImage:
            NetworkImage(user['photoUrl']),
      )
    : CircleAvatar(
        child: Text(
          (user['name'] ?? 'U')
              .toString()
              .trim()
              .substring(0, 1)
              .toUpperCase(),
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
          title: Text(
            user['name'] ?? '',
            style: const TextStyle(
              color: Colors.white,
            ),
          ),
          subtitle: Text(
            user['email'] ?? '',
            style: const TextStyle(
              color: Colors.white70,
            ),
          ),
          onTap: () {
            controller.openChat(user);
          },
        );
      },
    );
  },
),
     
      ),
    );
  }
}