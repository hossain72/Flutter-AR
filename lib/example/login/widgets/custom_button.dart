import 'package:flutter/material.dart';

class CustomButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;
  final bool isPrimary;

  const CustomButton({
    super.key,
    required this.text,
    required this.onPressed,
    required this.isPrimary,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 45,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: isPrimary ? const Color(0xFF6A1B9A) : Colors.white,
          foregroundColor: isPrimary ? Colors.white : const Color(0xFF6A1B9A),
          elevation: isPrimary ? 2 : 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(4),
            side: isPrimary
                ? BorderSide.none
                : const BorderSide(color: Color(0xFF6A1B9A)),
          ),
        ),
        child: Text(text),
      ),
    );
  }
}
