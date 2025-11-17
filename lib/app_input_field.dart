import 'package:flutter/material.dart';

class AppInputField extends StatelessWidget {
  final String lableText;
  final TextEditingController controller;
  final TextInputType textInputType;
  final IconData? icon;

  const AppInputField({
    super.key,
    required this.lableText,
    required this.controller,
    required this.textInputType,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: textInputType,
      decoration: InputDecoration(
        prefixIcon: icon != null ? Icon(icon) : null,
        label: Text(lableText),
        hintText: lableText,
        filled: true,
        fillColor: Colors.grey.shade100,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: Colors.blueAccent),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: Colors.deepPurple, width: 2),
        ),
      ),
    );
  }
}
