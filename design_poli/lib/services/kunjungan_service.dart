import 'package:design_poli/models/kunjungan.dart';
import 'package:design_poli/helpers/api_client.dart';
import 'package:dio/dio.dart';

class KunjunganService {
  Future<List<Kunjungan>> listData() async {
    final Response response = await ApiClient().get('kunjungan');
    final List data = response.data as List;
    List<Kunjungan> result = data
        .map((json) => Kunjungan.fromJson(json))
        .toList();
    return result;
  }

  Future<List<Kunjungan>> getAntrianData(String name) async {
    final Response response = await ApiClient().get('kunjungan/search/$name');
    final List data = response.data as List;
    List<Kunjungan> result = data
        .map((json) => Kunjungan.fromJson(json))
        .toList();
    return result;
  }

  Future<List<Kunjungan>> getAntrianByDokter(String name) async {
    final Response response = await ApiClient().get(
      'kunjungan/dokter/search/$name',
    );
    final List data = response.data as List;
    List<Kunjungan> result = data
        .map((json) => Kunjungan.fromJson(json))
        .toList();
    return result;
  }

  Future<Kunjungan> simpan(Kunjungan kunjungan) async {
    var data = kunjungan.toJson();
    final Response response = await ApiClient().post('kunjungan', data);
    Kunjungan result = Kunjungan.fromJson(response.data);
    return result;
  }

  Future<Kunjungan> getById(String id) async {
    final Response response = await ApiClient().get('kunjungan/$id');
    Kunjungan result = Kunjungan.fromJson(response.data);
    return result;
  }

  Future<Kunjungan> periksa(Kunjungan kunjungan, String id) async {
    var data = kunjungan.toJson();
    final Response response = await ApiClient().put(
      'kunjungan/$id/mulai',
      data,
    );
    Kunjungan result = Kunjungan.fromJson(response.data);
    return result;
  }

  Future<Kunjungan> selesai(Kunjungan kunjungan, String id) async {
    var data = kunjungan.toJson();
    final Response response = await ApiClient().put(
      'kunjungan/$id/selesai',
      data,
    );
    Kunjungan result = Kunjungan.fromJson(response.data);
    return result;
  }

  Future<Kunjungan> batal(Kunjungan kunjungan, String id) async {
    var data = kunjungan.toJson();
    final Response response = await ApiClient().put(
      'kunjungan/$id/batal',
      data,
    );
    Kunjungan result = Kunjungan.fromJson(response.data);
    return result;
  }

  // Future<void> autoBatal() async {
  //   await ApiClient().patch('kunjungan/auto-batal');
  // }
}
