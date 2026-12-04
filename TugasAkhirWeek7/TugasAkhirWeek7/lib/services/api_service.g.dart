// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'api_service.dart';

// **************************************************************************
// RetrofitGenerator
// **************************************************************************

class _ApiService implements ApiService {
  _ApiService(this._dio, {this.baseUrl, this.errorLogger}) {
    baseUrl ??= 'https://dummyjson.com';
  }

  final Dio _dio;
  String? baseUrl;
  final ParseErrorLogger? errorLogger;

  @override
  Future<Map<String, dynamic>> getProducts(int limit) async {
    final extra = <String, dynamic>{};
    final queryParameters = <String, dynamic>{r'limit': limit};
    final headers = <String, dynamic>{};
    const data = null;
    final options = _setStreamType<Map<String, dynamic>>(
      Options(method: 'GET', headers: headers, extra: extra)
          .compose(
            _dio.options,
            '/products',
            queryParameters: queryParameters,
            data: data,
          )
          .copyWith(baseUrl: _combineBaseUrls(_dio.options.baseUrl, baseUrl)),
    );
    final result = await _dio.fetch<Map<String, dynamic>>(options);
    return result.data!;
  }

  @override
  Future<Product> getProductDetail(int id) async {
    final extra = <String, dynamic>{};
    final queryParameters = <String, dynamic>{};
    final headers = <String, dynamic>{};
    const data = null;
    final options = _setStreamType<Product>(
      Options(method: 'GET', headers: headers, extra: extra)
          .compose(
            _dio.options,
            '/products/${id}',
            queryParameters: queryParameters,
            data: data,
          )
          .copyWith(baseUrl: _combineBaseUrls(_dio.options.baseUrl, baseUrl)),
    );
    final result = await _dio.fetch<Map<String, dynamic>>(options);
    late Product value;
    try {
      value = Product.fromJson(result.data!);
    } on Object catch (error, stackTrace) {
      errorLogger?.logError(error, stackTrace, options, response: result);
      rethrow;
    }
    return value;
  }

  @override
  Future<Product> createProduct(Map<String, dynamic> product) async {
    final extra = <String, dynamic>{};
    final queryParameters = <String, dynamic>{};
    final headers = <String, dynamic>{};
    final data = <String, dynamic>{}..addAll(product);
    final options = _setStreamType<Product>(
      Options(method: 'POST', headers: headers, extra: extra)
          .compose(
            _dio.options,
            '/products/add',
            queryParameters: queryParameters,
            data: data,
          )
          .copyWith(baseUrl: _combineBaseUrls(_dio.options.baseUrl, baseUrl)),
    );
    final result = await _dio.fetch<Map<String, dynamic>>(options);
    late Product value;
    try {
      value = Product.fromJson(result.data!);
    } on Object catch (error, stackTrace) {
      errorLogger?.logError(error, stackTrace, options, response: result);
      rethrow;
    }
    return value;
  }

  @override
  Future<Product> updateProduct(int id, Map<String, dynamic> product) async {
    final extra = <String, dynamic>{};
    final queryParameters = <String, dynamic>{};
    final headers = <String, dynamic>{};
    final data = <String, dynamic>{}..addAll(product);
    final options = _setStreamType<Product>(
      Options(method: 'PUT', headers: headers, extra: extra)
          .compose(
            _dio.options,
            '/products/${id}',
            queryParameters: queryParameters,
            data: data,
          )
          .copyWith(baseUrl: _combineBaseUrls(_dio.options.baseUrl, baseUrl)),
    );
    final result = await _dio.fetch<Map<String, dynamic>>(options);
    late Product value;
    try {
      value = Product.fromJson(result.data!);
    } on Object catch (error, stackTrace) {
      errorLogger?.logError(error, stackTrace, options, response: result);
      rethrow;
    }
    return value;
  }

  @override
  Future<Map<String, dynamic>> deleteProduct(int id) async {
    final extra = <String, dynamic>{};
    final queryParameters = <String, dynamic>{};
    final headers = <String, dynamic>{};
    const data = null;
    final options = _setStreamType<Map<String, dynamic>>(
      Options(method: 'DELETE', headers: headers, extra: extra)
          .compose(
            _dio.options,
            '/products/${id}',
            queryParameters: queryParameters,
            data: data,
          )
          .copyWith(baseUrl: _combineBaseUrls(_dio.options.baseUrl, baseUrl)),
    );
    final result = await _dio.fetch<Map<String, dynamic>>(options);
    return result.data!;
  }

  RequestOptions _setStreamType<T>(RequestOptions requestOptions) {
    if (T != dynamic &&
        !(requestOptions.responseType == ResponseType.bytes ||
            requestOptions.responseType == ResponseType.stream)) {
      if (T == String) {
        requestOptions.responseType = ResponseType.plain;
      } else {
        requestOptions.responseType = ResponseType.json;
      }
    }
    return requestOptions;
  }

  String _combineBaseUrls(String dioBaseUrl, String? baseUrl) {
    if (baseUrl == null || baseUrl.trim().isEmpty) {
      return dioBaseUrl;
    }
    final url = Uri.parse(baseUrl);
    if (url.isAbsolute) {
      return url.toString();
    }
    return Uri.parse(dioBaseUrl).resolveUri(url).toString();
  }
}
