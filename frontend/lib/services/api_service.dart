import 'dart:convert';
import 'dart:typed_data'; 
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  // static const String baseUrl = 'http://localhost:3000/api';
  static const String baseUrl = 'https://knot-co-ashy.vercel.app/api';
  
  static Future<Map<String, dynamic>> register(
      String username, String email, String password, String role) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/register'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'username': username,
          'email': email,
          'password': password,
          'role': role,
        }),
      );
      final data = jsonDecode(response.body);
      if (response.statusCode == 201) {
        return {'status': true, 'message': data['message']};
      } else {
        return {'status': false, 'message': data['message']};
      }
    } catch (e) {
      return {'status': false, 'message': 'Koneksi error: $e'};
    }
  }

  static Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'password': password}),
      );
      final data = jsonDecode(response.body);
      if (response.statusCode == 200) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('token', data['data']['token']);
        await prefs.setString('role', data['data']['role']);
        return {'status': true, 'message': data['message']};
      } else {
        return {'status': false, 'message': data['message']};
      }
    } catch (e) {
      return {'status': false, 'message': 'Koneksi error: $e'};
    }
  }

  // ==========================================
  // 2. PRODUK (CRUD & LIST)
  // ==========================================

  static Future<Map<String, dynamic>> getProducts() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');
      final response = await http.get(
        Uri.parse('$baseUrl/products'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );
      final data = jsonDecode(response.body);
      if (response.statusCode == 200) {
        return {'status': true, 'data': data['data']};
      } else {
        return {'status': false, 'message': data['message']};
      }
    } catch (e) {
      return {'status': false, 'message': 'Koneksi error: $e'};
    }
  }

  static Future<Map<String, dynamic>> createProduct({
    required String name,
    required String price,
    required String stock,
    required String description,
    required String categoryId,
    required String imagePath,
    required Uint8List imageBytes, 
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');

      var request = http.MultipartRequest('POST', Uri.parse('$baseUrl/products'));
      request.headers['Authorization'] = 'Bearer $token';
      request.fields['name'] = name;
      request.fields['price'] = price;
      request.fields['stock'] = stock;
      request.fields['description'] = description; 
      request.fields['category_id'] = categoryId; 

      request.files.add(
        http.MultipartFile.fromBytes('image', imageBytes, filename: imagePath.split('/').last),
      );

      var response = await request.send();
      var responseData = await response.stream.bytesToString();
      var data = jsonDecode(responseData);

      if (response.statusCode == 201) {
        return {'status': true, 'message': data['message']};
      } else {
        return {'status': false, 'message': data['message']};
      }
    } catch (e) {
      return {'status': false, 'message': 'Koneksi error: $e'};
    }
  }

  static Future<Map<String, dynamic>> updateProduct({
    required int productId,
    required String name,
    required String price,
    required String stock,
    required String description,
    required String categoryId,
    String? imagePath,
    Uint8List? imageBytes,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');

      var request = http.MultipartRequest('PUT', Uri.parse('$baseUrl/products/$productId'));
      request.headers['Authorization'] = 'Bearer $token';
      request.fields['name'] = name;
      request.fields['price'] = price;
      request.fields['stock'] = stock;
      request.fields['description'] = description;
      request.fields['category_id'] = categoryId;

      if (imageBytes != null) {
        request.files.add(
          http.MultipartFile.fromBytes('image', imageBytes, filename: 'product.jpg'),
        );
      }

      var response = await request.send();
      var responseData = await response.stream.bytesToString();
      var data = jsonDecode(responseData);

      if (response.statusCode == 200) {
        return {'status': true, 'message': data['message']};
      } else {
        return {'status': false, 'message': data['message']};
      }
    } catch (e) {
      return {'status': false, 'message': 'Koneksi error: $e'};
    }
  }

  static Future<Map<String, dynamic>> deleteProduct(int productId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');

      final response = await http.delete(
        Uri.parse('$baseUrl/products/$productId'),
        headers: {'Authorization': 'Bearer $token'},
      );
      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {'status': true, 'message': data['message']};
      } else {
        return {'status': false, 'message': data['message']};
      }
    } catch (e) {
      return {'status': false, 'message': 'Koneksi error: $e'};
    }
  }

  // ==========================================
  // 3. PESANAN / ORDERS
  // ==========================================

  static Future<Map<String, dynamic>> createOrder(
    List<Map<String, dynamic>> items, 
    String address, 
    String paymentMethod
  ) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');

      final response = await http.post(
        Uri.parse('$baseUrl/orders'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          "items": items,
          "address": address,
          "payment_method": paymentMethod
        }),
      );
      final data = jsonDecode(response.body);

      if (response.statusCode == 201) {
        return {'status': true, 'message': data['message']};
      } else {
        return {'status': false, 'message': data['message']};
      }
    } catch (e) {
      return {'status': false, 'message': 'Koneksi error: $e'};
    }
  }

  static Future<Map<String, dynamic>> getOrders() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');

      final response = await http.get(
        Uri.parse('$baseUrl/orders'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );
      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {'status': true, 'data': data['data']};
      } else {
        return {'status': false, 'message': data['message']};
      }
    } catch (e) {
      return {'status': false, 'message': 'Koneksi error: $e'};
    }
  }

  static Future<Map<String, dynamic>> getOrderDetail(int orderId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');

      final response = await http.get(
        Uri.parse('$baseUrl/orders/$orderId'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );
      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {'status': true, 'data': data['data']};
      } else {
        return {'status': false, 'message': data['message']};
      }
    } catch (e) {
      return {'status': false, 'message': 'Koneksi error: $e'};
    }
  }

  static Future<Map<String, dynamic>> updateOrderStatus(int orderId, String status) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');

      final response = await http.put(
        Uri.parse('$baseUrl/orders/$orderId'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({'status': status}),
      );
      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {'status': true, 'message': data['message']};
      } else {
        return {'status': false, 'message': data['message']};
      }
    } catch (e) {
      return {'status': false, 'message': 'Koneksi error: $e'};
    }
  }

  // ==========================================
  // 4. PROFIL USER
  // ==========================================

  static Future<Map<String, dynamic>> getProfile() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');

      final response = await http.get(
        Uri.parse('$baseUrl/auth/profile'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );
      final data = jsonDecode(response.body);
      
      if (response.statusCode == 200) {
        return {'status': true, 'data': data['data']['user']};
      } else {
        return {'status': false, 'message': data['message']};
      }
    } catch (e) {
      return {'status': false, 'message': 'Koneksi error: $e'};
    }
  }

  static Future<Map<String, dynamic>> updateProfile({
    required String username,
    required String bio,
    required String address,
    String? imagePath,
    Uint8List? imageBytes,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');

      var request = http.MultipartRequest('PUT', Uri.parse('$baseUrl/auth/profile'));
      request.headers['Authorization'] = 'Bearer $token';
      request.fields['username'] = username;
      request.fields['bio'] = bio;
      request.fields['address'] = address;

      if (imageBytes != null) {
        request.files.add(
          http.MultipartFile.fromBytes('profile_picture', imageBytes, filename: 'profile.jpg'),
        );
      }

      var response = await request.send();
      var responseData = await response.stream.bytesToString();
      var data = jsonDecode(responseData);

      if (response.statusCode == 200) {
        return {'status': true, 'message': data['message']};
      } else {
        return {'status': false, 'message': data['message'] ?? 'Gagal update'};
      }
    } catch (e) {
      return {'status': false, 'message': 'Koneksi error: $e'};
    }
  }

  // ==========================================
  // 5. CUSTOM REQUEST
  // ==========================================

    // 13. BUAT CUSTOM REQUEST (CUSTOMER)
  static Future<Map<String, dynamic>> createCustomRequest({
    required String title,
    required String description,
    required String budget,
    required String ownerId, // <-- TAMBAHAN
    String? imagePath,
    Uint8List? imageBytes,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');

      var request = http.MultipartRequest('POST', Uri.parse('$baseUrl/custom-requests'));
      request.headers['Authorization'] = 'Bearer $token';
      
      request.fields['title'] = title;
      request.fields['description'] = description;
      request.fields['budget'] = budget;
      request.fields['owner_id'] = ownerId; // <-- KIRIM OWNER_ID

      if (imageBytes != null) {
        request.files.add(
          http.MultipartFile.fromBytes('reference_image', imageBytes, filename: 'reference.jpg'),
        );
      }

      var response = await request.send();
      var responseData = await response.stream.bytesToString();
      var data = jsonDecode(responseData);

      if (response.statusCode == 201) {
        return {'status': true, 'message': data['message']};
      } else {
        return {'status': false, 'message': data['message']};
      }
    } catch (e) {
      return {'status': false, 'message': 'Koneksi error: $e'};
    }
  }

 
static Future<Map<String, dynamic>> getCustomRequests() async {
  try {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    final role = prefs.getString('role');

    print("ROLE LOGIN: $role");
    print("TOKEN TERSEDIA: ${token != null && token.isNotEmpty}");

    final response = await http.get(
      Uri.parse('$baseUrl/custom-requests'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    print("STATUS CODE: ${response.statusCode}");
    print("RESPONSE API: ${response.body}");

    final data = jsonDecode(response.body);

    if (response.statusCode == 200) {
      return {
        'status': true,
        'data': data['data']
      };
    } else {
      return {
        'status': false,
        'message': data['message'] ?? 'Gagal mengambil data'
      };
    }
  } catch (e) {
    print("ERROR CUSTOM REQUEST: $e");

    return {
      'status': false,
      'message': 'Koneksi error: $e'
    };
  }
}

  // 15. UPDATE STATUS CUSTOM REQUEST (OWNER)
  static Future<Map<String, dynamic>> updateCustomRequestStatus(int id, String status) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');

      final response = await http.put(
        Uri.parse('$baseUrl/custom-requests/$id'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({'status': status}),
      );
      
      // PRINT INI BUAT DEBUGGING DI TERMINAL FLUTTER
      print("RESPON UPDATE CUSTOM STATUS: ${response.body}");

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {'status': true, 'message': data['message']};
      } else {
        return {'status': false, 'message': data['message']};
      }
    } catch (e) {
      return {'status': false, 'message': 'Koneksi error: $e'};
    }
  }
    // 16. VERIFIKASI PENJUAL (UPLOAD KTP)
  static Future<Map<String, dynamic>> verifySeller({
    required String phoneNumber,
    required String imagePath,
    required Uint8List imageBytes,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');

      var request = http.MultipartRequest('PUT', Uri.parse('$baseUrl/auth/verify'));
      request.headers['Authorization'] = 'Bearer $token';
      request.fields['phone_number'] = phoneNumber;
      
      request.files.add(
        http.MultipartFile.fromBytes('ktp_image', imageBytes, filename: imagePath.split('/').last),
      );

      var response = await request.send();
      var responseData = await response.stream.bytesToString();
      var data = jsonDecode(responseData);

      if (response.statusCode == 200) {
        return {'status': true, 'message': data['message']};
      } else {
        return {'status': false, 'message': data['message']};
      }
    } catch (e) {
      return {'status': false, 'message': 'Koneksi error: $e'};
    }
  } 
}