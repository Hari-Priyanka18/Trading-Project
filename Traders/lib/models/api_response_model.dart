class ApiResponse<T> {
  final bool success;
  final String? message;
  final T? data;
  final dynamic errors;
  final dynamic timestamp;
  final int? statusCode;

  const ApiResponse({
    required this.success,
    this.message,
    this.data,
    this.errors,
    this.timestamp,
    this.statusCode,
  });

  factory ApiResponse.fromJson(
    Map<String, dynamic> json,
    T Function(dynamic json)? fromJsonT, {
    int? statusCode,
  }) {
    final hasErrors = json['errors'] != null || json['error'] != null;
    final isExplicitSuccess = json['success'] == true;
    final isHttpSuccess = statusCode != null && statusCode >= 200 && statusCode < 300;
    final resolvedSuccess = isExplicitSuccess || (json['success'] != false && isHttpSuccess && !hasErrors);

    final rawMessage = json['message'] as String? ??
        (json['error'] is String ? json['error'] as String : null) ??
        (json['detail'] as String?);

    dynamic payload = json['data'];
    if (payload == null && fromJsonT != null) {
      if (!json.containsKey('data') || json['activeEscrows'] != null || json['escrowId'] != null || json['settlementId'] != null || json['paymentId'] != null) {
        payload = json;
      }
    }

    return ApiResponse<T>(
      success: resolvedSuccess,
      message: rawMessage,
      data: payload != null && fromJsonT != null
          ? fromJsonT(payload)
          : (payload as T?),
      errors: json['errors'] ?? json['error'],
      timestamp: json['timestamp'],
      statusCode: statusCode,
    );
  }

  factory ApiResponse.success(T data, {String? message, int? statusCode}) {
    return ApiResponse<T>(
      success: true,
      data: data,
      message: message,
      statusCode: statusCode ?? 200,
    );
  }

  factory ApiResponse.error(String message, {dynamic errors, int? statusCode}) {
    return ApiResponse<T>(
      success: false,
      message: message,
      errors: errors,
      statusCode: statusCode ?? 400,
    );
  }

  bool get isSuccess => success;

  String get errorMessage {
    if (message != null && message!.isNotEmpty) {
      return message!;
    }
    if (errors != null) {
      if (errors is Map) {
        final entries = (errors as Map).entries;
        if (entries.isNotEmpty) {
          return '${entries.first.key}: ${entries.first.value}';
        }
      }
      return errors.toString();
    }
    return 'An unexpected error occurred';
  }
}
