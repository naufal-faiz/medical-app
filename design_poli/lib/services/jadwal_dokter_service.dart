import 'package:dio/dio.dart';
import 'package:design_poli/helpers/api_client.dart';
import 'package:design_poli/models/jadwal_dokter.dart';

class JadwalDokterService {
  Future<List<JadwalDokter>> listData() async {
    final Response response = await ApiClient().get('jadwal-dokter');
    final List data = response.data as List;
    List<JadwalDokter> result = data
        .map((json) => JadwalDokter.fromJson(json))
        .toList();
    return result;
  }

  Future<List<JadwalDokter>> getJadwal({String? hari, String? query}) async {
    String url = 'jadwal-dokter';
    List<String> params = [];
    if (hari != null && hari.isNotEmpty) params.add('hari=$hari');
    if (query != null && query.isNotEmpty) params.add('search=$query');

    if (params.isNotEmpty) {
      url += '?${params.join('&')}';
    }

    final Response response = await ApiClient().get(url);
    final List data = response.data as List;
    return data.map((json) => JadwalDokter.fromJson(json)).toList();
  }

  Future<List<JadwalDokter>> getByNama(String name) async {
    final Response response = await ApiClient().get(
      'jadwal-dokter/search/$name',
    );
    final List data = response.data as List;
    List<JadwalDokter> result = data
        .map((json) => JadwalDokter.fromJson(json))
        .toList();
    return result;
  }

  Future<JadwalDokter> simpan(JadwalDokter jadwal) async {
    var data = jadwal.toJson();
    final Response response = await ApiClient().post('jadwal-dokter', data);
    JadwalDokter result = JadwalDokter.fromJson(response.data);
    return result;
  }

  // Future<JadwalDokter> ubah(JadwalDokter jadwal, String id) async {
  //   var data = jadwal.toJson();
  //   final Response response = await ApiClient().put('jadwal-dokter/$id', data);
  //   JadwalDokter result = JadwalDokter.fromJson(response.data);
  //   return result;
  // }

  Future<JadwalDokter> getById(String id) async {
    final Response response = await ApiClient().get('jadwal-dokter/$id');
    JadwalDokter result = JadwalDokter.fromJson(response.data);
    return result;
  }

  Future<JadwalDokter> hapus(JadwalDokter jadwal) async {
    final Response response = await ApiClient().delete(
      'jadwal-dokter/${jadwal.id}',
    );
    JadwalDokter result = JadwalDokter.fromJson(response.data);
    return result;
  }
}
