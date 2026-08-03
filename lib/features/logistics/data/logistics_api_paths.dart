class LogisticsApiPaths {
  const LogisticsApiPaths._();

  static const String _base = '/api/v1';

  // Auth (Laravel Sanctum)
  static const String authLogin = '$_base/auth/login';
  static const String authLogout = '$_base/auth/logout';
  static const String authMe = '$_base/auth/me';
  static const String driverFcmToken = '$_base/driver/fcm-token';

  // Tickets
  static const String tickets = '$_base/driver/tickets';
  static const String driverLocation = '$_base/driver/location';
  static const String noveltyReasons = '$_base/driver/novelty-reasons';
  static const String driverNotifications = '$_base/driver/notifications';

  static String ticketDetail(String ticketId) => '$tickets/$ticketId';
  static String changeStatus(String ticketId) =>
      '$tickets/$ticketId/change-status';
  static String evidence(String ticketId) => '$tickets/$ticketId/evidence';
  static String novelties(String ticketId) => '$tickets/$ticketId/novelties';
  static String failedDelivery(String ticketId) =>
      '$tickets/$ticketId/failed-delivery';
  static String markNotificationRead(String id) =>
      '$driverNotifications/$id/read';
}
