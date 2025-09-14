import 'package:flutter/foundation.dart';
import 'logger.dart';

/// Global error handling utility
class ErrorHandler {
  /// Handle and log errors consistently
  static String handleError(dynamic error, [StackTrace? stackTrace, String? context]) {
    String userMessage;
    String logMessage = context != null ? '$context: ' : '';

    if (error is Exception) {
      final errorMessage = error.toString();

      if (errorMessage.contains('Connection timeout') ||
          errorMessage.contains('SocketException') ||
          errorMessage.contains('Network error')) {
        userMessage = 'Please check your internet connection and try again.';
        logMessage += 'Network error: $errorMessage';
      } else if (errorMessage.contains('timeout') || errorMessage.contains('Timeout')) {
        userMessage = 'Request timed out. Please try again.';
        logMessage += 'Timeout error: $errorMessage';
      } else if (errorMessage.contains('Failed to load')) {
        userMessage = 'Unable to load data. Please try again.';
        logMessage += 'Data loading error: $errorMessage';
      } else {
        userMessage = 'Something went wrong. Please try again.';
        logMessage += 'Application error: $errorMessage';
      }
    } else {
      userMessage = 'An unexpected error occurred. Please try again.';
      logMessage += 'Unexpected error: ${error.toString()}';
    }

    // Log the error
    Logger.error(logMessage, error, stackTrace, context);

    return userMessage;
  }

  /// Handle network errors specifically
  static String handleNetworkError(dynamic error, [String? endpoint]) {
    final context = endpoint != null ? 'API ($endpoint)' : 'Network';
    return handleError(error, null, context);
  }

  /// Handle storage errors specifically
  static String handleStorageError(dynamic error, [String? operation]) {
    final context = operation != null ? 'Storage ($operation)' : 'Storage';
    return handleError(error, null, context);
  }

  /// Handle sharing errors specifically
  static String handleSharingError(dynamic error, [String? platform]) {
    final context = platform != null ? 'Sharing ($platform)' : 'Sharing';
    final message = handleError(error, null, context);

    // For sharing errors, provide more specific guidance
    if (error.toString().contains('No Activity found')) {
      return platform != null
          ? '$platform is not installed on your device.'
          : 'The sharing app is not available.';
    }

    return message;
  }

  /// Show error to user with proper context
  static void showErrorToUser(dynamic error, {
    String? context,
    String? fallbackMessage,
    bool logError = true,
  }) {
    if (logError) {
      Logger.error('Showing error to user', error, null, context);
    }

    // In a real app, you might show a snackbar, dialog, or other UI element
    // For now, we just handle the error message formatting
    final message = fallbackMessage ?? handleError(error, null, context);

    // This could be enhanced to show actual UI feedback
    if (kDebugMode) {
      debugPrint('ERROR SHOWN TO USER: $message');
    }
  }
}