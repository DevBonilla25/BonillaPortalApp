class LogisticsApiPaths {
  const LogisticsApiPaths._();

  // Contrato preliminar para el backend logistico. Ajustar en Fase 8 cuando
  // el README/API real este disponible en el workspace.
  static const String base = '/api/logistics/mobile';
  static const String tickets = '$base/tickets';
  static const String syncEvents = '$base/sync/events';

  static String ticketDetail(String ticketId) => '$tickets/$ticketId';
  static String ticketEvents(String ticketId) => '$tickets/$ticketId/events';
}
