import 'package:dio/dio.dart';
import '../config/api_config.dart';
import '../models/models.dart';
import 'storage_service.dart';

/// API Service for communicating with Maybe Finance backend
class ApiService {
  late final Dio _dio;
  final StorageService _storageService;

  ApiService({required StorageService storageService})
      : _storageService = storageService {
    _dio = Dio(
      BaseOptions(
        baseUrl: ApiConfig.apiBaseUrl,
        connectTimeout: const Duration(milliseconds: ApiConfig.connectionTimeout),
        receiveTimeout: const Duration(milliseconds: ApiConfig.receiveTimeout),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: _onRequest,
        onError: _onError,
      ),
    );
  }

  Future<void> _onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    // Add auth token if available
    final token = await _storageService.getAccessToken();
    if (token != null) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  Future<void> _onError(
    DioException error,
    ErrorInterceptorHandler handler,
  ) async {
    // Handle 401 - Token expired
    if (error.response?.statusCode == 401) {
      try {
        final refreshed = await _refreshToken();
        if (refreshed) {
          // Retry the request
          final token = await _storageService.getAccessToken();
          error.requestOptions.headers['Authorization'] = 'Bearer $token';
          final response = await _dio.fetch(error.requestOptions);
          return handler.resolve(response);
        }
      } catch (e) {
        // Refresh failed, user needs to login again
      }
    }
    handler.next(error);
  }

  Future<bool> _refreshToken() async {
    try {
      final refreshToken = await _storageService.getRefreshToken();
      final deviceId = await _storageService.getDeviceId();

      if (refreshToken == null || deviceId == null) return false;

      final response = await _dio.post(
        ApiConfig.authRefresh,
        data: {
          'refresh_token': refreshToken,
          'device': {'device_id': deviceId},
        },
        options: Options(headers: {'Authorization': ''}), // Remove old token
      );

      final tokens = AuthTokens.fromJson(response.data as Map<String, dynamic>);
      await _storageService.saveTokens(tokens);
      return true;
    } catch (e) {
      return false;
    }
  }

  // ============ Auth Endpoints ============

  Future<Map<String, dynamic>> signup({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
    required Map<String, dynamic> device,
  }) async {
    final response = await _dio.post(
      ApiConfig.authSignup,
      data: {
        'user': {
          'email': email,
          'password': password,
          'first_name': firstName,
          'last_name': lastName,
        },
        'device': device,
      },
    );
    return response.data as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
    required Map<String, dynamic> device,
    String? otpCode,
  }) async {
    final response = await _dio.post(
      ApiConfig.authLogin,
      data: {
        'email': email,
        'password': password,
        'device': device,
        if (otpCode != null) 'otp_code': otpCode,
      },
    );
    return response.data as Map<String, dynamic>;
  }

  // ============ Accounts Endpoints ============

  Future<Map<String, dynamic>> getAccounts({
    int page = 1,
    int perPage = 25,
  }) async {
    final response = await _dio.get(
      ApiConfig.accounts,
      queryParameters: {
        'page': page,
        'per_page': perPage,
      },
    );
    return response.data as Map<String, dynamic>;
  }

  // ============ Transactions Endpoints ============

  Future<Map<String, dynamic>> getTransactions({
    int page = 1,
    int perPage = 25,
    String? accountId,
    List<String>? accountIds,
    String? categoryId,
    List<String>? categoryIds,
    String? merchantId,
    String? startDate,
    String? endDate,
    double? minAmount,
    double? maxAmount,
    List<String>? tagIds,
    String? search,
    String? type,
  }) async {
    final queryParams = <String, dynamic>{
      'page': page,
      'per_page': perPage,
    };

    if (accountId != null) queryParams['account_id'] = accountId;
    if (accountIds != null) queryParams['account_ids'] = accountIds;
    if (categoryId != null) queryParams['category_id'] = categoryId;
    if (categoryIds != null) queryParams['category_ids'] = categoryIds;
    if (merchantId != null) queryParams['merchant_id'] = merchantId;
    if (startDate != null) queryParams['start_date'] = startDate;
    if (endDate != null) queryParams['end_date'] = endDate;
    if (minAmount != null) queryParams['min_amount'] = minAmount;
    if (maxAmount != null) queryParams['max_amount'] = maxAmount;
    if (tagIds != null) queryParams['tag_ids'] = tagIds;
    if (search != null) queryParams['search'] = search;
    if (type != null) queryParams['type'] = type;

    final response = await _dio.get(
      ApiConfig.transactions,
      queryParameters: queryParams,
    );
    return response.data as Map<String, dynamic>;
  }

  Future<Transaction> getTransaction(String id) async {
    final response = await _dio.get('${ApiConfig.transactions}/$id');
    return Transaction.fromJson(response.data as Map<String, dynamic>);
  }

  Future<Transaction> createTransaction(Transaction transaction) async {
    final response = await _dio.post(
      ApiConfig.transactions,
      data: transaction.toCreateJson(),
    );
    return Transaction.fromJson(response.data as Map<String, dynamic>);
  }

  Future<Transaction> updateTransaction(
    String id,
    Map<String, dynamic> updates,
  ) async {
    final response = await _dio.patch(
      '${ApiConfig.transactions}/$id',
      data: updates,
    );
    return Transaction.fromJson(response.data as Map<String, dynamic>);
  }

  Future<void> deleteTransaction(String id) async {
    await _dio.delete('${ApiConfig.transactions}/$id');
  }

  // ============ Chat Endpoints ============

  Future<List<Map<String, dynamic>>> getChats() async {
    final response = await _dio.get(ApiConfig.chats);
    return (response.data as List).cast<Map<String, dynamic>>();
  }

  Future<Map<String, dynamic>> createChat() async {
    final response = await _dio.post(ApiConfig.chats);
    return response.data as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> getChat(String id) async {
    final response = await _dio.get('${ApiConfig.chats}/$id');
    return response.data as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> sendMessage(String chatId, String content) async {
    final response = await _dio.post(
      '${ApiConfig.chats}/$chatId/messages',
      data: {'content': content},
    );
    return response.data as Map<String, dynamic>;
  }
}
