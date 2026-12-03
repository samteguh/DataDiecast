import 'package:flutter/material.dart';

class CustomHeader extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final bool showBackButton;

  const CustomHeader({
    super.key,
    required this.title,
    this.showBackButton = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white, // Warna kotak header (putih)
        boxShadow: [
          BoxShadow(
            color: Colors.black12, // Warna bayangan
            offset: Offset(0, 2), // Arah bayangan (ke bawah)
            blurRadius: 4, // Tingkat keburaman bayangan
          ),
        ],
      ),
      child: SafeArea(
        bottom: false, // Agar tidak memotong konten di bawahnya
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Teks di Tengah
              Text(
                title,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF3F4E88), // Warna biru gelap DataDiecast
                ),
              ),
              
              // Tombol Back (Jika showBackButton = true)
              if (showBackButton)
                Align(
                  alignment: Alignment.centerLeft,
                  child: InkWell(
                    onTap: () => Navigator.pop(context),
                    child: const Icon(
                      Icons.arrow_back_ios_new,
                      color: Color(0xFF3F4E88),
                      size: 20,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  // Wajib diimplementasikan jika menggunakan PreferredSizeWidget
  @override
  Size get preferredSize => const Size.fromHeight(60.0);
}