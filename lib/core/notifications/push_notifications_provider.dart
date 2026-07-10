import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui';
import 'package:bonilla_portal/core/notifications/logistics_fcm_token_sync_service.dart';
import 'package:bonilla_portal/core/notifications/operational_notification_service.dart';
import 'package:bonilla_portal/core/utils/shared_pref.dart';
import 'package:bonilla_portal/features/auth/data/users_provider.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:http/http.dart' as http;

import 'package:bonilla_portal/core/network/environment.dart';

class PushNotificationsProvider {
  AndroidNotificationChannel? channel;
  FlutterLocalNotificationsPlugin? flutterLocalNotificationsPlugin;
  OperationalNotificationService? operationalNotificationService;
  final LogisticsFcmTokenSyncService logisticsFcmTokenSyncService =
      LogisticsFcmTokenSyncService();
  bool _initialized = false;
  bool _listenersRegistered = false;
  final String _url = Environment.apiBonillaPortal;
  final String _api = '/api/ApiAccess';

  void configureOperationalNotifications(
    OperationalNotificationService service,
  ) {
    operationalNotificationService = service;
  }

  // Inicializar las notificaciones push con canales personalizados
  Future<void> initPushNotifications() async {
    if (_initialized) return;
    flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();

    // Definir el sonido personalizado (debes colocar el archivo de sonido en la carpeta res/raw)
    const String soundFileName = 'notification_sound'; // sin extensión

    // Crear el canal de notificación con personalización
    channel = AndroidNotificationChannel(
      'custom_channel', // ID del canal
      'Custom Notifications', // Nombre del canal visible para el usuario
      description: 'Este canal se utiliza para notificaciones importantes', // Descripción del canal
      importance: Importance.high,
      sound: RawResourceAndroidNotificationSound(soundFileName), // Sonido personalizado
      enableLights: false, // Habilitar luces LED
      enableVibration: true, // Habilitar vibración
      playSound: true, // Reproducir sonido
      ledColor: const Color.fromARGB(255, 255, 0, 0), // Color de la luz LED (rojo)
      vibrationPattern: Int64List.fromList([0, 1000, 500, 1000]), // Patrón de vibración
    );

    /*
        Incluir archivos de sonido personalizados:
          Si deseas usar un sonido personalizado, necesitas:

          Colocar el archivo de sonido en la carpeta android/app/src/main/res/raw/. Debes crear la carpeta raw si no existe.

          El archivo debe estar en formato .mp3 o .wav.
          Referenciar el archivo en el código como lo hice en el ejemplo:

          dart
          Copiar código
          sound: RawResourceAndroidNotificationSound('notification_sound')
          En este caso, si el archivo de sonido es notification_sound.mp3, debes referenciarlo sin la extensión.

          3. Configurar luces LED y vibración:
          Luces LED: Puedes habilitar luces LED con el parámetro enableLights: true y configurar el color con ledColor.
          Vibración: Puedes habilitar vibración con enableVibration: true y definir un patrón de vibración con vibrationPattern.
          El patrón se define en milisegundos (por ejemplo, [0, 1000, 500, 1000] significa vibrar durante 1 segundo, parar 0.5 segundos,
          y luego vibrar otro segundo).
     */
    // Crear el canal en Android
    await flutterLocalNotificationsPlugin?.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>()?.createNotificationChannel(
      channel!,
    );

    const androidSettings = AndroidInitializationSettings('launch_background');
    const iosSettings = DarwinInitializationSettings();
    const initializationSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );
    await flutterLocalNotificationsPlugin?.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: (response) {
        operationalNotificationService?.handleLocalNotificationPayload(
          response.payload,
        );
      },
    );

    // Configuración de presentación de notificaciones en primer plano para iOS
    await FirebaseMessaging.instance.setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );
    await cacheCurrentFcmToken();
    await syncLogisticsFcmToken();
    FirebaseMessaging.instance.onTokenRefresh.listen((token) {
      SharedPref().saveFirebaseToken(token);
      syncLogisticsFcmToken(force: true);
    });
    _initialized = true;
  }

  void onMessageListener() async {
    if (_listenersRegistered) return;
    _listenersRegistered = true;

    FirebaseMessaging.instance
        .getInitialMessage()
        .then((RemoteMessage? message) {
      if (message != null) {
        operationalNotificationService?.handleRemoteData(message.data);
      }
    });

    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      print('NUEVA NOTIFICACION EN PRIMER PLANO');

      operationalNotificationService?.refreshTicketFromData(message.data);
      _showForegroundNotification(message);
    });

    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      print('A new onMessageOpenedApp event was published!');
      operationalNotificationService?.handleRemoteData(message.data);
    });
  }

  Future<String?> cacheCurrentFcmToken() async {
    final token = await FirebaseMessaging.instance.getToken();
    SharedPref().saveFirebaseToken(token);
    return token;
  }

  Future<bool> syncLogisticsFcmToken({bool force = false}) {
    return logisticsFcmTokenSyncService.syncIfPossible(force: force);
  }

  void _showForegroundNotification(RemoteMessage message) {
    final ch = channel;
    if (ch == null) return;

    final notification = message.notification;
    final title = notification?.title ?? message.data['title']?.toString();
    final body = notification?.body ?? message.data['body']?.toString();
    if (title == null && body == null) return;

    flutterLocalNotificationsPlugin?.show(
      message.messageId?.hashCode ?? message.data.hashCode,
      title,
      body,
      NotificationDetails(
        android: AndroidNotificationDetails(
          ch.id,
          ch.name,
          channelDescription: ch.description,
          icon: 'launch_background',
          importance: Importance.high,
          priority: Priority.high,
          sound: const RawResourceAndroidNotificationSound('notification_sound'),
          playSound: true,
          enableVibration: true,
        ),
        iOS: const DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
      payload: operationalNotificationService?.encodePayload(message.data),
    );
  }

  void saveToken(String idUser) async {
    final token = await FirebaseMessaging.instance.getToken();
    if (token == null) return;
    UsersProvider usersProvider = UsersProvider();
    await usersProvider.updateNotificationToken(idUser, token);
  }

  Future<void> sendMessage(String to, Map<String, dynamic> data, String title, String body) async {
    Uri url = Uri.https('fcm.googleapis.com', '/v1/projects/portal-bonilla/messages:send');

    // Obtén el token de acceso desde el backend (Está implementado en la API ASP.NET)
    String accessToken = await getAccessTokenFromBackend();
    //print('Token de acceso OAuth: $accessToken');  // Verifica el token
    print('Enviando notificación a través de FCM V1 con token de acceso: $accessToken');

    await http.post(
      url,
      headers: <String, String>{
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $accessToken',  // Token de acceso OAuth 2.0
      },
      body: jsonEncode(
          <String, dynamic>{
            'message': <String, dynamic>{
              'token': to,  // Token del dispositivo al que se envía el mensaje
              'notification': <String, dynamic>{
                'body': body,
                'title': title,
              },
              'data': data,
            }
          }
      ),
    );

  }

  // Mueve esta función fuera de `sendMessageMultiple`
  Future<String> getAccessTokenFromBackend() async {

    // URL del backend donde obtienes el token
    Uri url = Uri.parse('$_url$_api/notifications/token');

    // Hacer la solicitud HTTP al backend
    final response = await http.get(url);

    if (response.statusCode == 200) {
      // Decodificar la respuesta
      var jsonResponse = jsonDecode(response.body);
      return jsonResponse['accessToken'];
    } else {
      throw Exception('Error al obtener el token de acceso');
    }
  }

// Función para enviar mensajes a múltiples dispositivos
  Future<void> sendMessageMultiple(List<String> toList, Map<String, dynamic> data, String title, String body) async {
    Uri url = Uri.https('fcm.googleapis.com', '/v1/projects/portal-bonilla/messages:send');

    // Obtén el token de acceso desde el backend (deberías implementarlo en tu API ASP.NET)
    String accessToken = await getAccessTokenFromBackend();

    await http.post(
      url,
      headers: <String, String>{
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $accessToken',  // Token de acceso OAuth 2.0
      },
      body: jsonEncode(
        <String, dynamic>{
          'message': <String, dynamic>{
            'notification': <String, dynamic>{
              'body': body,
              'title': title,
            },
            'data': data,
            'tokens': toList,  // Lista de tokens de dispositivos
          }
        },
      ),
    );
  }



















/*

  // Listener para recibir notificaciones
  void onMessageListener() async {

    // SEGUNDO PLANO
    FirebaseMessaging.instance.getInitialMessage().then((RemoteMessage message) {
      if (message != null) {
        print("Mensaje inicial recibido: $message");
      }
    });

    //Recibir notificaciones en primer plano
    FirebaseMessaging.onMessage.listen((RemoteMessage message) async {
      RemoteNotification notification = message.notification;
      AndroidNotification android = message.notification?.android;

      print('Mensaje recibido en primer plano: ${message.notification?.title} - ${message.notification?.body}');

      await flutterLocalNotificationsPlugin.show(
        notification.hashCode,
        notification.title,
        notification.body,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'high_importance_channel',
            'High Importance Notifications',
            //description: 'Este canal se utiliza para notificaciones importantes',
            icon: 'launch_background',
            playSound: true,
            enableLights: false,  // Desactivamos completamente las luces LED
            enableVibration: true,  // Solo dejamos la vibración
            importance: Importance.high,
            priority: Priority.high,
          ),
        ),
      );

    });

    /*
      5. Ajustar la importancia del canal:
        Importance: Puedes ajustar la importancia de las notificaciones con el parámetro Importance. Las opciones son:
        Importance.min: Notificaciones de muy baja importancia, no mostrarán sonido ni vibración.
        Importance.low: Notificaciones silenciosas pero visibles.
        Importance.default: Notificaciones estándar.
        Importance.high: Notificaciones de alta prioridad que mostrarán sonido y vibración.
        Resumen de lo que puedes personalizar:
        Sonido personalizado: Usa sonidos específicos para ciertos tipos de notificaciones.
        Luces LED: Configura colores personalizados para las luces LED (solo en dispositivos que lo soporten).
        Vibración: Define patrones de vibración para notificaciones importantes.
        Importancia y prioridad: Ajusta el comportamiento y la visibilidad de la notificación.
     */


    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      print('La aplicación fue abierta desde una notificación');
    });
  }

  // Enviar notificaciones a múltiples usuarios
  Future<void> sendMessageMultiple(
      List<String> toList, Map<String, dynamic> data, String title, String body) async {
    try {
      Uri url = Uri.https('fcm.googleapis.com', '/fcm/send');

      final response = await http.post(
        url,
        headers: <String, String>{
          'Content-Type': 'application/json',
          'Authorization': 'key=AAAAMlxmOFM:APA91bEXj6-nCmKUs4_GbAUzMN62e3iL6RsV6zDLQwdEkELSrlWvPqYc4EReuaHoC5hyhC5K3X__EGBAAUyU0P9BV4qm9d4-iSh9Am8Ks6dDzBPxhd_1XgR0XygsLjOK4BIvJz1c7-tW'
        },
        body: jsonEncode(<String, dynamic>{
          'notification': <String, dynamic>{
            'body': body,
            'title': title,
          },
          'priority': 'high',
          'ttl': '4500s',
          'data': data,
          'registration_ids': toList
        }),
      );

      if (response.statusCode == 200) {
        print("Notificaciones enviadas exitosamente");
      } else {
        print("Error enviando notificaciones: ${response.body}");
      }
    } catch (e) {
      print("Error enviando notificaciones: $e");
    }
  }

 */
}
