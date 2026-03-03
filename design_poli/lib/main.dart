import 'package:design_poli/helpers/user_info.dart';
import 'package:design_poli/pages/home_page.dart';
import 'package:design_poli/pages/login_page.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  runApp(const PoliGami());
}

class PoliGami extends StatelessWidget {
  const PoliGami({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "Poli Gami",
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: const Color.fromARGB(106, 208, 243, 231),
        fontFamily: GoogleFonts.poppins().fontFamily,
        textTheme: GoogleFonts.poppinsTextTheme(Theme.of(context).textTheme),
        useMaterial3: true,
      ),
      home: FutureBuilder(
        future: UserInfo().getToken(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasData) {
            return const HomePage();
          } else {
            return const LoginPage();
          }
        },
      ),
    );
  }
}
