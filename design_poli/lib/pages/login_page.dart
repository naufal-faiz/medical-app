import 'package:design_poli/pages/home_page.dart';
import 'package:design_poli/pages/register_page.dart';
import 'package:design_poli/services/login_service.dart';
import 'package:ionicons/ionicons.dart';
import 'package:flutter/material.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _usernameCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _isLoading = false;
  bool _obscurePassword = true;

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    // Memanggil LoginService
    final String? role = await LoginService().login(
      _usernameCtrl.text,
      _passwordCtrl.text,
    );

    setState(() {
      _isLoading = false;
    });

    if (!mounted) return;

    if (role != null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Login Berhasil sebagai $role")));

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => HomePage()),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Username atau Password salah!")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Container(
            margin: EdgeInsets.all(16),
            padding: EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 20,
                  offset: Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              children: [
                Text(
                  "Hai!",
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).primaryColor,
                  ),
                ),
                Text(
                  "Selamat Datang di Aplikasi",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).primaryColor,
                  ),
                ),
                // hide Image.asset("assets/images/login.png"),
                // hide Text(
                // hide   "Brought To You Exclusively by",
                // hide   style: TextStyle(
                // hide     fontSize: 14,
                // hide     fontWeight: FontWeight.bold,
                // hide     color: Theme.of(context).primaryColor,
                // hide   ),
                // hide ),
                // hide Text(
                // hide   "Gischa Adinda Melinda Iman (Gami Teams!)",
                // hide   style: TextStyle(
                // hide     fontSize: 11,
                // hide     fontWeight: FontWeight.bold,
                // hide     color: Theme.of(context).primaryColor,
                // hide   ),
                // hide ),
                const SizedBox(height: 10),
                Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      TextFormField(
                        controller: _usernameCtrl,
                        decoration: InputDecoration(
                          // border: InputBorder.none,
                          labelText: "No Telepon / No Rekam Medis / SIP",
                          icon: Icon(Ionicons.person),
                          iconColor: Theme.of(context).primaryColor,
                          labelStyle: TextStyle(
                            color: Theme.of(context).primaryColor,
                          ),
                        ),
                        validator: (v) => v == null || v.isEmpty
                            ? "Harap isi username"
                            : null,
                      ),
                      const SizedBox(height: 4),
                      TextFormField(
                        keyboardType: TextInputType.visiblePassword,
                        controller: _passwordCtrl,
                        decoration: InputDecoration(
                          // border: InputBorder.none,
                          labelText: "Password",
                          icon: Icon(Ionicons.lock_closed),
                          iconColor: Theme.of(context).primaryColor,
                          labelStyle: TextStyle(
                            color: Theme.of(context).primaryColor,
                          ),
                          suffixIcon: IconButton(
                            onPressed: () {
                              setState(() {
                                _obscurePassword = !_obscurePassword;
                              });
                            },
                            icon: Icon(
                              _obscurePassword
                                  ? Ionicons.eye_off_outline
                                  : Ionicons.eye_outline,
                              color: Theme.of(context).primaryColor,
                            ),
                          ),
                        ),
                        obscureText: _obscurePassword,
                        validator: (v) => v == null || v.isEmpty
                            ? "Harap isi password"
                            : null,
                      ),
                      const SizedBox(height: 30),
                      _isLoading
                          ? const CircularProgressIndicator()
                          : SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: _handleLogin,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Theme.of(
                                    context,
                                  ).primaryColor,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                                child: const Text(
                                  "Login",
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                      const SizedBox(height: 10),
                    ],
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      "Belum punya akun? ",
                      style: TextStyle(color: Theme.of(context).primaryColor),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => RegisterPage(),
                          ),
                        );
                      },
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.zero,
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: Text(
                        "daftar disini",
                        style: TextStyle(
                          color: Theme.of(context).primaryColor,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
      // hide bottomNavigationBar: Padding(
      // hide   padding: const EdgeInsets.all(20),
      // hide   child:
      // hide Column(
      // hide crossAxisAlignment: CrossAxisAlignment.center,
      // hide mainAxisSize: MainAxisSize.min,
      // hide children: [
      // hide Row(
      // hide   mainAxisAlignment: MainAxisAlignment.center,
      // hide   children: [
      // hide     Text(
      // hide       "Created By ",
      // hide       style: TextStyle(
      // hide         fontSize: 14,
      // hide         color: Theme.of(context).primaryColor,
      // hide       ),
      // hide     ),
      // hide     Text(
      // hide       "Naufal",
      // hide       style: TextStyle(
      // hide         fontSize: 16,
      // hide         fontWeight: FontWeight.bold,
      // hide         color: Theme.of(context).primaryColor,
      // hide       ),
      // hide     ),
      // hide   ],
      // hide ),
      // hide Text(
      // hide "© 2026 Gami Teams!",
      // hide style: TextStyle(
      // hide color: Theme.of(context).primaryColor,
      // hide fontSize: 12,
      // hide ),
      // hide ),
      // hide ],
      // hide ),
      // hide ),
    );
  }
}
