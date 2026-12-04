import 'package:dio/dio.dart';

import '../models/product.dart';
import '../services/api_service.dart';
import '../services/dio_client.dart';

class ProductRepository {
  final ApiService _apiService;

  ProductRepository({ApiService? apiService})
    : _apiService = apiService ?? ApiService(DioClient.createDio());

  // Mengambil daftar produk
  Future<List<Product>> getProducts({int limit = 4}) async {
    try {
      final response = await _apiService.getProducts(limit);
      final rawProducts = response['products'];

      if (rawProducts is! List) {
        throw const FormatException(
          'Format daftar produk dari API tidak sesuai.',
        );
      }

      return rawProducts
          .whereType<Map>()
          .map((item) => Product.fromJson(Map<String, dynamic>.from(item)))
          .toList();
    } on DioException catch (error) {
      throw Exception(_handleDioError(error));
    } catch (error) {
      throw Exception('Gagal memuat daftar produk: $error');
    }
  }

  // Mengambil detail produk berdasarkan ID
  Future<Product> getProductDetail(int id) async {
    try {
      return await _apiService.getProductDetail(id);
    } on DioException catch (error) {
      throw Exception(_handleDioError(error));
    } catch (error) {
      throw Exception('Gagal memuat detail produk: $error');
    }
  }

  // Menambahkan produk baru
  Future<Product> createProduct({
    required String title,
    required double price,
    required String description,
    required String thumbnail,
  }) async {
    try {
      final payload = <String, dynamic>{
        'title': title,
        'price': price,
        'description': description,
        'thumbnail': thumbnail,
        'category': 'mobile-accessories',
        'rating': 4.5,
      };

      return await _apiService.createProduct(payload);
    } on DioException catch (error) {
      throw Exception(_handleDioError(error));
    } catch (error) {
      throw Exception('Gagal menambahkan produk: $error');
    }
  }

  // Memperbarui data produk
  Future<Product> updateProduct({required Product product}) async {
    try {
      final payload = product.toJson()..remove('id');

      return await _apiService.updateProduct(product.id, payload);
    } on DioException catch (error) {
      throw Exception(_handleDioError(error));
    } catch (error) {
      throw Exception('Gagal memperbarui produk: $error');
    }
  }

  // Menghapus produk berdasarkan ID
  Future<void> deleteProduct(int id) async {
    try {
      await _apiService.deleteProduct(id);
    } on DioException catch (error) {
      throw Exception(_handleDioError(error));
    } catch (error) {
      throw Exception('Gagal menghapus produk: $error');
    }
  }

  // Menangani berbagai jenis error dari Dio
  String _handleDioError(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return 'Waktu koneksi atau pemrosesan data habis. '
            'Periksa koneksi internet dan coba lagi.';

      case DioExceptionType.badResponse:
        final statusCode = error.response?.statusCode;

        switch (statusCode) {
          case 400:
            return 'Permintaan tidak valid (400). '
                'Periksa data yang dikirim.';

          case 401:
            return 'Akses tidak diizinkan (401).';

          case 404:
            return 'Produk atau endpoint tidak ditemukan (404).';

          case 500:
            return 'Server sedang mengalami gangguan (500). '
                'Coba lagi nanti.';

          default:
            return 'Permintaan gagal dengan status $statusCode.';
        }

      case DioExceptionType.connectionError:
        final details = error.error?.toString().toLowerCase() ?? '';

        if (details.contains('socketexception') ||
            details.contains('failed host lookup')) {
          return 'Tidak ada koneksi internet. '
              'Periksa jaringan perangkat.';
        }

        return 'Tidak dapat terhubung ke server. '
            'Periksa koneksi internet.';

      case DioExceptionType.cancel:
        return 'Permintaan dibatalkan.';

      case DioExceptionType.badCertificate:
        return 'Sertifikat keamanan server tidak dapat diverifikasi.';

      case DioExceptionType.unknown:
        final details = error.error?.toString().toLowerCase() ?? '';

        if (details.contains('socketexception') ||
            details.contains('failed host lookup')) {
          return 'Tidak ada koneksi internet. '
              'Periksa jaringan perangkat.';
        }

        return error.message ??
            'Terjadi kesalahan jaringan yang tidak diketahui.';
    }
  }
}
