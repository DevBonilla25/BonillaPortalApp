class LogisticsApiPaths {
  const LogisticsApiPaths._();

  static const String _base = '/api/v1';

  // Auth (Laravel Sanctum)
  static const String authLogin = '$_base/auth/login';
  static const String authLogout = '$_base/auth/logout';
  static const String authMe = '$_base/auth/me';
  static const String driverFcmToken = '$_base/driver/fcm-token';
  static const String maintenanceOrders = '$_base/driver/maintenance-orders';

  // Tickets
  static const String tickets = '$_base/driver/tickets';
  static const String driverLocation = '$_base/driver/location';
  static const String noveltyReasons = '$_base/driver/novelty-reasons';
  static const String driverNotifications = '$_base/driver/notifications';
  static const String deliveryRoutes = '$_base/delivery-routes';
  static const String driverRouteStart = '$_base/driver/routes/start';
  static const String pickupOrders = '$_base/driver/pickup-orders';

  static String pickupOrderDetail(String id) => '$pickupOrders/$id';
  static String pickupOrderEvents(String id) => '$pickupOrders/$id/events';

  static String deliveryRouteDetail(String id) => '$deliveryRoutes/$id';
  static String deliveryRouteEvents(String id) => '$deliveryRoutes/$id/events';
  static String deliveryRouteNovelties(String id) => '$deliveryRoutes/$id/novelties';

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
