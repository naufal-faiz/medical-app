import 'package:dio/dio.dart';
import 'package:design_poli/helpers/api_client.dart';
import 'package:design_poli/models/rekam_medis.dart';

class RekamMedisService {
  Future<List<RekamMedis>> listData() async {
    final Response response = await ApiClient().get('rekam-medis');
    final List data = response.data as List;
    List<RekamMedis> result = data.map((json) => RekamMedis.fromJson(json)).toList();
    return result;
  }

  Future<RekamMedis> simpan(RekamMedis rekamMedis) async {
    var data = rekamMedis.toJson();
    final Response response = await ApiClient().post('rekam-medis', data);
    RekamMedis result = RekamMedis.fromJson(response.data);
    return result;
  }

  Future<List<RekamMedis>> getByPasien(String id) async {
    final Response response = await ApiClient().get('rekam-medis/pasien/$id');
    final List data = response.data as List;
    List<RekamMedis> result = data.map((json) => RekamMedis.fromJson(json)).toList();
    return result;
  }

  Future<RekamMedis> getById(String id) async {
    final Response response = await ApiClient().get('rekam-medis/$id');
    RekamMedis result = RekamMedis.fromJson(response.data);
    return result;
  }
}
