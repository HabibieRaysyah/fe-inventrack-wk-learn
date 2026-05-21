import 'dart:io';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:inventory_apps/config/api_config.dart';
import 'package:inventory_apps/models/item_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ItemService {
  // mengambil token dari shared_prefrence dan  membuat headers otomatis
  Future<Map<String, String>> _getHeaders() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString("token") ?? "";
    return {
      "Authorization": "Bearer $token",
      'Content-Type': 'application/json',
    };
  }

  //GET ALL ITEMS
  Future<List<ItemModel>> getItems() async {
    final url = Uri.parse('${ApiConfig.baseUrl}/items');
    final headers = await _getHeaders();
    try {
      final response = await http.get(url, headers: headers);

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        final List<dynamic> dataList = responseData['data'] ?? [];
        return dataList.map((json) => ItemModel.fromJson(json)).toList();
      } else {
        throw Exception("Gagal memuat data barang : ${response.statusCode}");
      }
    } catch (err) {
      throw Exception("Terjadi keselahan $err");
    }
  }

  Future<ItemModel> creatItem({
    required String name,
    required String stock,
    required File imageFile,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString("token") ?? "";
    // hit endpoint api
    final url = Uri.parse("${ApiConfig.baseUrl}/items");
    // method yang digunakn
    var req = http.MultipartRequest("POST", url);

    req.headers['Authorization'] = 'Bearer ${token}';
    req.fields['name'] = name;
    req.fields['stock'] = stock;
    req.files.add(await http.MultipartFile.fromPath('image', imageFile.path));

    try {
      var streamedResponse = await req.send();
      var res = await http.Response.fromStream(streamedResponse);
      if (res.statusCode == 200 || res.statusCode == 201) {
        final Map<String, dynamic> responseData = json.decode(res.body);
        return ItemModel.fromJson(responseData['data']);
      } else {
        throw Exception("Gagal Menyimpan data : ${res.statusCode}");
      }
    } catch (err) {
      throw Exception("Error");
    }
  }

  //UPDATE ITEM
  Future<ItemModel> updateItem({
    required int id,
    required String name,
    required String stock,
    File? newImage,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString("token") ?? "";
    // hit endpoint api
    final url = Uri.parse("${ApiConfig.baseUrl}/items/$id");
    // method yang digunakn
    var req = http.MultipartRequest("POST", url);

    req.headers['Authorization'] = 'Bearer ${token}';
    req.fields['name'] = name;
    req.fields['stock'] = stock;
    if (newImage != null) {
      req.files.add(await http.MultipartFile.fromPath('image', newImage.path));
    }
    try {
      var streamedResponse = await req.send();
      var res = await http.Response.fromStream(streamedResponse);
      if (res.statusCode == 200 || res.statusCode == 201) {
        final Map<String, dynamic> responseData = json.decode(res.body);
        return ItemModel.fromJson(responseData['data']);
      } else {
        throw Exception("Gagal Mengubah data : ${res.statusCode}");
      }
    } catch (err) {
      throw Exception("Error ${err}");
    }
  }

  // // POST ITEMS
  // Future<List<ItemModel>> postItems(dynamic name, stock, image) async {
  //   final url = Uri.parse('${ApiConfig.baseUrl}/items');
  //   final headers = await _getHeaders();
  //   try {
  //     final response = await http.post(url, headers: headers, body: {
  //       "name" : name,
  //       "stock" : stock,
  //       "image" : image
  //     });

  //     if (response.statusCode == 200) {
  //       final Map<String, dynamic> responseData = json.decode(response.body);
  //       final List<dynamic> dataList = responseData['data'] ?? [];
  //       return dataList.map((json) => ItemModel.fromJson(json)).toList();
  //     } else {
  //       throw Exception("Gagal memuat data barang : ${response.statusCode}");
  //     }
  //   } catch (err) {
  //     throw Exception("Terjadi keselahan $err");
  //   }
  // }

  // POST ITEMS
  // Future<void> postItems(String name, String stock, File? image) async {
  //   final url = Uri.parse('${ApiConfig.baseUrl}/items');
  //   final perfs = await SharedPreferences.getInstance();
  //   final token = perfs.getString("token") ?? "";
  //   final headers = await _getHeaders();
  //   try {
  //     var req = http.MultipartRequest('POST', url);
  //     req.headers;

  //     req.fields['name'] = name;
  //     req.fields['stock'] = stock;

  //     if (image != null) {
  //       req.files.add(await http.MultipartFile.fromPath('image', image.path));
  //     }

  //     var streamedResponse = await req.send();
  //     var res = await http.Response.fromStream(streamedResponse);

  //     if (res.statusCode == 200 || res.statusCode == 201) {
  //       return;
  //     } else {
  //       throw Exception("Gagal menyimpan data barang : ${res.statusCode}");
  //     }
  //   } catch (err) {
  //     throw Exception("Terjadi keselahan $err");
  //   }
  // }
}
