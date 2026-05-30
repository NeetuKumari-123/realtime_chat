

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:get/get.dart';
import 'package:realtime_chat_app/app/utils/consts/colors.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../services/auth_service.dart';



class AuthController extends GetxController {
  final AuthService _authService = AuthService.instance;

  RxBool isLoading = false.obs;
  Rxn<User> currentUser = Rxn<User>();

 @override
void onInit() {
  currentUser.value = _authService.currentUser;

  FirebaseMessaging.instance.onTokenRefresh.listen(
    (token) async {
      final uid =
          FirebaseAuth.instance.currentUser?.uid;

      if (uid != null) {
        await FirebaseFirestore.instance
            .collection('users')
            .doc(uid)
            .update({
          'fcmToken': token,
        });
      }
    },
  );

  super.onInit();
}

  Future<void> loginWithGoogle() async {
    try {
      isLoading.value = true;

      final credential = await _authService.signInWithGoogle();

      if (credential != null) {
        currentUser.value = credential.user;

        Get.snackbar(
              colorText: AppColors.white,
          'Success',
          'Google Sign In Successful',
        );


        final fcmToken = await getFcmToken();
print("FCM TOKEN => $fcmToken");
await FirebaseFirestore.instance
    .collection('users')
    .doc(credential.user!.uid)
    .set({
  'uid': credential.user!.uid,
  'name': credential.user!.displayName,
  'email': credential.user!.email,
  'photoUrl': credential.user!.photoURL,
  'fcmToken': fcmToken,
  'isOnline': true,
  'createdAt': FieldValue.serverTimestamp(),
}, SetOptions(merge: true));

Get.offAllNamed('/home');
     
      }
    } catch (e) {
    
    print(e.toString());
      Get.snackbar(
        colorText: AppColors.white,
        'Error',
        e.toString(),
      );
    } finally {
      isLoading.value = false;
    }
  }
Future<String?> getFcmToken() async {
  await FirebaseMessaging.instance.requestPermission();

  return await FirebaseMessaging.instance.getToken();
}
  Future<void> loginWithApple() async {
    try {
      isLoading.value = true;

      final credential = await _authService.signInWithApple();

      if (credential != null) {
        currentUser.value = credential.user;

        Get.snackbar(
          colorText: AppColors.white,
          'Success',
          'Apple Sign In Successful',
        );
      }
    } catch (e) {

      Get.snackbar(
          colorText: AppColors.white,
        'Error',
        e.toString(),
      );
    } finally {
      isLoading.value = false;
    }
  }

}