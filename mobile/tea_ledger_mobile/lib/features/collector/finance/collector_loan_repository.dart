import 'package:dio/dio.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_endpoints.dart';

import 'collector_loan_model.dart';

class CollectorLoanRepository {
  CollectorLoanRepository(this._apiClient);

  final ApiClient _apiClient;

  Future<List<CollectorLoan>> getLoans({required String farmerId}) async {
    final response = await _apiClient.dio.get(
      ApiEndpoints.collectorLoans,

      queryParameters: {'farmerId': farmerId},
    );

    if (response.data is! List) {
      throw const FormatException('Invalid loan list response.');
    }

    return (response.data as List)
        .map(
          (item) =>
              CollectorLoan.fromJson(Map<String, dynamic>.from(item as Map)),
        )
        .toList();
  }

  Future<CollectorLoan> getLoanDetails(String loanId) async {
    final response = await _apiClient.dio.get(
      ApiEndpoints.collectorLoanDetail(loanId),
    );

    return CollectorLoan.fromJson(
      Map<String, dynamic>.from(response.data as Map),
    );
  }

  Future<void> createLoan({
    required String farmerId,
    required double principalAmount,
    DateTime? issuedAt,
    String? notes,
  }) async {
    await _apiClient.dio.post(
      ApiEndpoints.createFarmerLoan(farmerId),

      data: {
        'principalAmount': principalAmount,

        if (issuedAt != null) 'issuedAt': issuedAt.toUtc().toIso8601String(),

        if (notes != null && notes.trim().isNotEmpty) 'notes': notes.trim(),
      },
    );
  }

  Future<void> recordRepayment({
    required String loanId,
    required double amount,
    required String paymentMethod,
    DateTime? paidAt,
    String? reference,
    String? notes,
  }) async {
    await _apiClient.dio.post(
      ApiEndpoints.recordLoanRepayment(loanId),

      data: {
        'amount': amount,

        'paymentMethod': paymentMethod,

        if (paidAt != null) 'paidAt': paidAt.toUtc().toIso8601String(),

        if (reference != null && reference.trim().isNotEmpty)
          'reference': reference.trim(),

        if (notes != null && notes.trim().isNotEmpty) 'notes': notes.trim(),
      },
    );
  }

  String getErrorMessage(Object error) {
    if (error is DioException) {
      final data = error.response?.data;

      if (data is Map) {
        final errors = data['errors'];

        if (errors is Map) {
          final messages = <String>[];

          for (final value in errors.values) {
            if (value is List) {
              messages.addAll(value.map((e) => e.toString()));
            }
          }

          if (messages.isNotEmpty) {
            return messages.join('\n');
          }
        }

        final message = data['message'];

        if (message is String && message.isNotEmpty) {
          return message;
        }
      }

      switch (error.response?.statusCode) {
        case 400:
          return 'Please check the entered information.';

        case 401:
          return 'Your session has expired.';

        case 403:
          return 'You cannot access this farmer’s loans.';

        case 404:
          return 'Loan record was not found.';

        case 409:
          return 'This transaction cannot be completed.';

        case 500:
          return 'Server error. Refresh records before retrying.';
      }

      return 'Unable to connect. Check your connection '
          'and refresh records before retrying a transaction.';
    }

    if (error is FormatException) {
      return 'Invalid finance response from the server.';
    }

    return 'Unable to complete the operation.';
  }
}
