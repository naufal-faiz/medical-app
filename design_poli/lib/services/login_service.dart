import 'package:dio/dio.dart';
import 'package:design_poli/helpers/api_client.dart';
import 'package:design_poli/helpers/user_info.dart';

class LoginService {
  Future<String?> login(String username, String password) async {
    try {
      final Response response = await ApiClient().post('auth/login', {
        'username': username,
        'password': password,
      });
      if (response.statusCode == 200) {
        final user = response.data['user'];
        await UserInfo().setToken("admin"); // Token dummy/session
        await UserInfo().setUserID(user['id'].toString());
        await UserInfo().setUsername(user['nama']);
        await UserInfo().setRole(user['role']); // Simpan role
        if (user['identity'] != null) {
          await UserInfo().setIdentity(user['identity']);
        }
        return user['role']; // Mengembalikan role (admin/dokter)
      }
    } catch (e) {
      // Handle error (misal: password salah atau koneksi gagal)
    }
    return null;
  }
}
