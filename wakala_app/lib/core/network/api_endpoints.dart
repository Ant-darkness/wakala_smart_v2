import 'api_contract.dart';

abstract final class ApiEndpoints {
  ApiEndpoints._();

  static const String health = '${ApiContract.apiVersion}/health';

  // Authentication
  static const String login = '${ApiContract.apiVersion}/auth/login';
  static const String register = '${ApiContract.apiVersion}/auth/register';
  static const String logout = '${ApiContract.apiVersion}/auth/logout';
  static const String refreshToken = '${ApiContract.apiVersion}/auth/refresh';
  static const String forgotPassword =
      '${ApiContract.apiVersion}/auth/forgot-password';
  static const String resetPassword =
      '${ApiContract.apiVersion}/auth/reset-password';
  static const String changePassword =
      '${ApiContract.apiVersion}/auth/change-password';
  static const String currentUser = '${ApiContract.apiVersion}/auth/me';

  // Synchronization
  static const String syncPush = '${ApiContract.apiVersion}/sync/push';
  static const String syncPull = '${ApiContract.apiVersion}/sync/pull';
  static const String syncStatus = '${ApiContract.apiVersion}/sync/status';

  // Business
  static const String users = '${ApiContract.apiVersion}/users';
  static const String accounts = '${ApiContract.apiVersion}/accounts';
  static const String transactions = '${ApiContract.apiVersion}/transactions';
  static const String expenses = '${ApiContract.apiVersion}/expenses';
  static const String debtors = '${ApiContract.apiVersion}/debtors';
  static const String dailyRegisters =
      '${ApiContract.apiVersion}/daily-registers';
  static const String notifications = '${ApiContract.apiVersion}/notifications';

  // Subscription
  static const String subscription = '${ApiContract.apiVersion}/subscription';
  static const String subscriptionStatus =
      '${ApiContract.apiVersion}/subscription/status';
}
