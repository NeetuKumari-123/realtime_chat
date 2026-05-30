import 'package:get/get.dart';

import '../modules/auth/bindings/auth_binding.dart';
import '../modules/auth/views/auth_view.dart';
import '../modules/chatview/bindings/chatview_binding.dart';
import '../modules/chatview/views/chatview_view.dart';
import '../modules/home/bindings/home_binding.dart';
import '../modules/home/views/home_view.dart';
import '../modules/splash/bindings/splash_binding.dart';
import '../modules/splash/views/splash_view.dart';

part 'app_routes.dart';

class AppPages {
  AppPages._();

  static const INITIAL = Routes.SPLASH;

  static final routes = [
    GetPage(
      name: _Paths.AUTH,
      page: () => const AuthView(),
      transition: Transition.cupertino,
      binding: AuthBinding(),
    ),
    GetPage(
      name: _Paths.HOME,
      page: () => const HomeView(),
      transition: Transition.cupertino,
      binding: HomeBinding(),
    ),
    GetPage(
      name: _Paths.SPLASH,
      page: () => const SplashView(),
      transition: Transition.cupertino,
      binding: SplashBinding(),
    ),
    GetPage(
      name: _Paths.CHATVIEW,
      page: () => const ChatviewView(),
      transition: Transition.cupertino,
      binding: ChatviewBinding(),
    ),
 
  ];
}
