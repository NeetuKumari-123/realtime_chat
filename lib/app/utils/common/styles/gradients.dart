import 'package:flutter/material.dart';

import '../../consts/colors.dart';

class AppGradients {
  static const LinearGradient authBackground = LinearGradient(
    colors: [
   AppColors.primaryDark,
      AppColors.secondaryDark,
      AppColors.tertiaryDark,
    ],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
}