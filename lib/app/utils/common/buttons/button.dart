
import 'package:flutter/material.dart';


class AppButton extends StatelessWidget {
  final String title;
  final String? iconText;
  final String? imagePath;

  final Color backgroundColor;
  final Color textColor;
  final Color? borderColor;

  final VoidCallback onTap;

  const AppButton({
    super.key,
    required this.title,
    this.iconText,
    this.imagePath,
    required this.backgroundColor,
    required this.textColor,
    this.borderColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bool hasLeading =
        (iconText != null && iconText!.isNotEmpty) ||
        (imagePath != null && imagePath!.isNotEmpty);

    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Container(
        height: 62,
        width: double.infinity,
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: borderColor ?? Colors.transparent,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(.15),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: hasLeading
            ? Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (imagePath != null)
                    Image.asset(
                      imagePath!,
                      height: 24,
                      width: 24,
                      fit: BoxFit.contain,
                    ),

                  if (iconText != null)
                    Text(
                      iconText!,
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: textColor,
                      ),
                    ),

                  const SizedBox(width: 14),

                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      color: textColor,
                    ),
                  ),
                ],
              )
            : Center(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    color: textColor,
                  ),
                ),
              ),
      ),
    );
  }
}