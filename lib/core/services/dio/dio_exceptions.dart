import 'dart:io';
import 'package:dio/dio.dart';

class DioExceptions implements Exception {
  final String errorMessage;
  final int? statusCode;

  DioExceptions.fromDioError(DioException dioError)
      : statusCode = dioError.response?.statusCode,
        errorMessage = _mapError(dioError);

  static String _mapError(DioException dioError) {
    switch (dioError.type) {
      case DioExceptionType.cancel:
        return 'Request to the server was cancelled.';
      case DioExceptionType.connectionTimeout:
        return 'Connection timed out.';
      case DioExceptionType.receiveTimeout:
        return 'Request receive timeout.';
      case DioExceptionType.badResponse:
        final code = dioError.response?.statusCode;
        if (code == 404) {
          return 'Product not found in database.';
        }
        if (code == 429) {
          return 'Too many requests. Please wait a moment.';
        }
        final data = dioError.response?.data;
        if (data is Map && data['detail'] != null) {
          return data['detail'].toString();
        }
        return 'Server error ($code).';
      case DioExceptionType.unknown:
        if (dioError.error is SocketException) {
          return 'No Internet Connection.';
        } else {
          return 'Unexpected error occurred.';
        }
      default:
        return 'Something went wrong.';
    }
  }

  @override
  String toString() => errorMessage;
}
