import 'package:dio/dio.dart';
import 'package:design_poli/helpers/api_client.dart';
import 'package:design_poli/models/dokter.dart';

class DokterService {
  Future<List<Dokter>> listData() async {
    final Response response = await ApiClient().get('dokter');
    final List data = response.data as List;
    List<Dokter> result = data.map((json) => Dokter.fromJson(json)).toList();
    return result;
  }

  Future<Dokter> simpan(Dokter dokter) async {
    var data = dokter.toJson();
    final Response response = await ApiClient().post('dokter', data);
    Dokter result = Dokter.fromJson(response.data);
    return result;
  }

  Future<Dokter> ubah(Dokter dokter, String id) async {
    var data = dokter.toJson();
    final Response response = await ApiClient().put('dokter/$id', data);
    Dokter result = Dokter.fromJson(response.data);
    return result;
  }

  Future<Dokter> getById(String id) async {
    final Response response = await ApiClient().get('dokter/$id');
    Dokter result = Dokter.fromJson(response.data);
    return result;
  }

  Future<List<Dokter>> getByNama(String name) async {
    final Response response = await ApiClient().get('dokter/search/$name');
    final List data = response.data as List;
    List<Dokter> result = data.map((json) => Dokter.fromJson(json)).toList();
    return result;
  }

  Future<Dokter> hapus(Dokter dokter) async {
    final Response response = await ApiClient().delete('dokter/${dokter.id}');
    Dokter result = Dokter.fromJson(response.data);
    return result;
  }

  Future<List<Dokter>> getAvailable({
    required int poliId,
    required String tanggal,
    required String jam,
  }) async {
    final Response response = await ApiClient().get(
      'dokter/available?poli_id=$poliId&tanggal=$tanggal&jam=$jam',
    );

    final List data = response.data as List;
    return data.map((e) => Dokter.fromJson(e)).toList();
  }
}
