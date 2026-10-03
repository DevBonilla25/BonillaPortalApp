class Environment {
  // Un error comun es mandar con hhtps:// y son los ( // ) que no me permite conectar

  static const String apiBonillaPortal = "http://10.10.10.116:7291";

  /// static const String apiBonillaPortal = "https://equipoti-001-site1.ftempurl.com";

  /// Backend logisitico con dominio propio Namecheap con Cloudfare
  /// static const String apiLogistics = "https://api.megaferreteriabonilla.com";




  /// Backend logístico local (Laravel).
  /// En emulador Android usar 10.0.2.2 en lugar de 127.0.0.1.
  static const String apiLogistics = "http://10.10.10.116:8000";

  /// Backend logistico pre-produccion pruebas de campo
  //  static const String apiLogistics = "https://cycles-throughout-practices-tiny.trycloudflare.com";
}
