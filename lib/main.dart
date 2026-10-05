import 'package:bonilla_portal/features/account/presentation/account_page.dart';
import 'package:bonilla_portal/core/navigation/app_route_generator.dart';
import 'package:bonilla_portal/core/app_update/app_update_info.dart';
import 'package:bonilla_portal/core/app_update/app_update_page.dart';
import 'package:bonilla_portal/features/pallets/transfers/presentation/reclame_create_page.dart';
import 'package:bonilla_portal/features/pallets/transfers/presentation/transfers_create_page.dart';
import 'package:bonilla_portal/features/pallets/transfers/presentation/pallet_transfer_history_page.dart';
import 'package:bonilla_portal/core/notifications/operational_notification_service.dart';
import 'package:bonilla_portal/core/notifications/push_notifications_provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:bonilla_portal/features/auth/presentation/login_page.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bonilla_portal/features/auth/presentation/register_page.dart';
import 'package:bonilla_portal/core/utils/my_colors.dart';
import 'package:bonilla_portal/core/utils/splashScreen.dart';
import 'package:flutter/services.dart';
import 'package:intl/date_symbol_data_local.dart';

PushNotificationsProvider pushNotificationsProvider =
    PushNotificationsProvider();
final GlobalKey<NavigatorState> appNavigatorKey = GlobalKey<NavigatorState>();

Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  if (Firebase.apps.isEmpty) {
    await Firebase.initializeApp();
  }
  // Manejar mensajes en segundo plano
  debugPrint('Mensaje en segundo plano: ${message.messageId}');
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('es');
  await Firebase.initializeApp();

  // Configurar el manejo de mensajes en segundo plano
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  runApp(
    ProviderScope(
      child: MyApp(pushNotificationsProvider: pushNotificationsProvider),
    ),
  );
}

class MyApp extends ConsumerStatefulWidget {
  final PushNotificationsProvider pushNotificationsProvider;

  const MyApp({Key? key, required this.pushNotificationsProvider})
    : super(key: key);

  @override
  ConsumerState<MyApp> createState() => _MyAppState();
}

class _MyAppState extends ConsumerState<MyApp> {
  @override
  void initState() {
    super.initState();
    widget.pushNotificationsProvider.configureOperationalNotifications(
      OperationalNotificationService(navigatorKey: appNavigatorKey),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await widget.pushNotificationsProvider.initPushNotifications();
      widget.pushNotificationsProvider.onMessageListener();
      await _requestNotificationPermissions();
    });
  }

  // Solicitar permisos de notificación para iOS (si aplica)
  Future<void> _requestNotificationPermissions() async {
    await FirebaseMessaging.instance.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: appNavigatorKey,
      title: 'Grupo Bonilla',
      debugShowCheckedModeBanner: false,
      initialRoute: 'splashscreen',
      onGenerateRoute: AppRouteGenerator.onGenerateRoute,
      routes: {
        'splashscreen': (BuildContext context) => const SplashScreen(),
        'login': (BuildContext context) => const LoginPage(),
        'app/update/mock': (BuildContext context) => const AppUpdatePage(
          updateInfo: AppUpdateInfo(
            updateRequired: true,
            currentBuildNumber: 1,
            minimumBuildNumber: 2,
            title: 'Actualizacion de Bonilla Portal',
            message:
                'Esta version de Bonilla Portal ya no esta disponible. Toca Descargar para obtener la version mas reciente.',
            downloadUrl: 'https://firebase.google.com/docs/app-distribution',
          ),
        ),
        'register': (BuildContext context) => const RegisterPage(),
        'user/account': (BuildContext context) => const AccountPage(),
        'transfers/create': (BuildContext context) =>
            const TransfersCreatePage(),
        'reclame/create': (BuildContext context) => const ReclameCreatePage(),
        'pallet/transfer/history': (BuildContext context) =>
            const PalletTransferHistoryPage(pallet: null),
      },
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: MyColors.secondyColor,
          brightness: Brightness.light,
        ),
        appBarTheme: AppBarTheme(
          elevation: 0,
          backgroundColor: MyColors.secondyColor,
          foregroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
          iconTheme: const IconThemeData(color: Colors.white),
          actionsIconTheme: const IconThemeData(color: Colors.white),
          titleTextStyle: const TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
