import 'package:bonilla_portal/features/account/presentation/account_page.dart';
import 'package:bonilla_portal/features/logistics/presentation/logistics_home_page.dart';
import 'package:bonilla_portal/features/logistics/presentation/logistics_ticket_detail_page.dart';
import 'package:bonilla_portal/features/logistics/presentation/logistics_tickets_list_page.dart';
import 'package:bonilla_portal/features/pallets/presentation/pallets_list_page.dart';
import 'package:bonilla_portal/features/transfers/presentation/reclame_create_page.dart';
import 'package:bonilla_portal/features/transfers/presentation/transfers_create_page.dart';
import 'package:bonilla_portal/features/transfers/presentation/transfers_list_page.dart';
import 'package:bonilla_portal/features/transfers/presentation/pallet_transfer_history_page.dart';
import 'package:bonilla_portal/core/notifications/push_notifications_provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:bonilla_portal/features/catalog/presentation/catalog_category_list_page.dart';
import 'package:bonilla_portal/features/catalog/presentation/catalog_home_page.dart';
import 'package:bonilla_portal/features/dashboard/presentation/dashboard_page.dart';
import 'package:bonilla_portal/features/catalog/presentation/catalog_product_list_page.dart';
import 'package:bonilla_portal/features/catalog/presentation/catalog_sub_subcategory_list_page.dart';
import 'package:bonilla_portal/features/catalog/presentation/catalog_subcategory_list_page.dart';
import 'package:bonilla_portal/features/auth/presentation/login_page.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bonilla_portal/features/auth/presentation/register_page.dart';
import 'package:bonilla_portal/core/utils/my_colors.dart';
import 'package:bonilla_portal/core/utils/splashScreen.dart';
import 'package:flutter/services.dart';

PushNotificationsProvider pushNotificationsProvider = PushNotificationsProvider();

Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // Manejar mensajes en segundo plano
  print('Mensaje en segundo plano: ${message.messageId}');
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  // Configurar el manejo de mensajes en segundo plano
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  // Inicializar las notificaciones push y configurar canales
  await pushNotificationsProvider.initPushNotifications();
  // Configurar las orientaciones de pantalla
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]).then((_) {
    runApp(
      ProviderScope(
        child: MyApp(pushNotificationsProvider: pushNotificationsProvider),
      ),
    );
  });
}

class MyApp extends StatefulWidget {
  final PushNotificationsProvider pushNotificationsProvider;

  const MyApp({Key? key, required this.pushNotificationsProvider}) : super(key: key);

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  void initState() {
    super.initState();

    // Utiliza la instancia de PushNotificationsProvider pasada desde el main
    widget.pushNotificationsProvider.onMessageListener();  // Escuchar mensajes de notificación

    // (Opcional) Solicitar permisos de notificación en iOS si es necesario
    _requestNotificationPermissions();
  }

  // Solicitar permisos de notificación para iOS (si aplica)
  void _requestNotificationPermissions() {
    FirebaseMessaging.instance.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
        title: 'Grupo Bonilla',
        debugShowCheckedModeBanner: false,
        initialRoute: 'splashscreen',
        routes: {
          'splashscreen': (BuildContext context) => const SplashScreen(),
          'login': (BuildContext context) => const LoginPage(),
          'register': (BuildContext context) => const RegisterPage(),
          // Página principal por defecto (dashboard)
          'home': (BuildContext context) => const DashboardPage(),
          'dashboard': (BuildContext context) => const DashboardPage(),
          'catalog/home': (BuildContext context) => const CatalogHomePage(),
          'user/account': (BuildContext context) => const AccountPage(),
          'categories/list': (BuildContext context) => const CatalogCategoryListPage(),
          'subcategories/list': (BuildContext context) => const CatalogSubcategoryListPage(),
          'sub/subcategories/list': (BuildContext context) => const CatalogSubSubcategoryListPage(),
          'products/list': (BuildContext context) => const CatalogProductListPage(),
          'pallets/list': (BuildContext context) => const PalletsListPage(),
          'user/pallets/list': (BuildContext context) => const PalletsListPage(),
          'transfers/create': (BuildContext context) => const TransfersCreatePage(),
          'reclame/create': (BuildContext context) => const ReclameCreatePage(),
          'transfers/list': (BuildContext context) => const TransfersListPage(),
          'pallet/transfer/history': (BuildContext context) =>  const PalletTransferHistoryPage(pallet: null),
          'logistics/home': (BuildContext context) => const LogisticsHomePage(),
          'logistics/tickets': (BuildContext context) => const LogisticsTicketsListPage(),
          'logistics/ticket/detail': (BuildContext context) => const LogisticsTicketDetailPage(),
          'roles': (BuildContext context) => Scaffold(
                appBar: AppBar(title: const Text('Seleccionar rol')),
                body: const Center(
                  child: Text('Pendiente de pantalla de roles.'),
                ),
              ),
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
