import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class SearchBarWidget extends StatelessWidget {
  final Function(String) onTextChanged;

  const SearchBarWidget({required this.onTextChanged, super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      key: key,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withAlpha((0.2 * 255).toInt()),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: TextField(
        onChanged: onTextChanged,
        style: GoogleFonts.fredoka(
          fontSize: 18,
          color: Colors.black87,
        ),
        decoration: InputDecoration(
          hintText: 'Procurar hospitais...',
          hintStyle: GoogleFonts.fredoka(color: Colors.grey),
          prefixIcon: Icon(Icons.search, color: Colors.teal),
          contentPadding: EdgeInsets.symmetric(vertical: 14),
          border: InputBorder.none,
        ),
      ),
    );
  }
}
