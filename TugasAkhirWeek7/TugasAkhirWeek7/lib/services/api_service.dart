import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import '../models/product.dart';

part 'api_service.g.dart';

/// Retrofit service untuk CRUD produk melalui DummyJSON.
@RestApi(baseUrl: 'https://dummyjson.com')
abstract class ApiService {
  factory ApiService(Dio dio, {String? baseUrl}) = _ApiService;

  @GET('/products')
  Future<Map<String, dynamic>> getProducts(@Query('limit') int limit);

  @GET('/products/{id}')
  Future<Product> getProductDetail(@Path('id') int id);

  @POST('/products/add')
  Future<Product> createProduct(@Body() Map<String, dynamic> product);

  @PUT('/products/{id}')
  Future<Product> updateProduct(
    @Path('id') int id,
    @Body() Map<String, dynamic> product,
  );

  @DELETE('/products/{id}')
  Future<Map<String, dynamic>> deleteProduct(@Path('id') int id);
}
