import 'package:bonilla_portal/src/pages/client/my_account/user_account_page.dart';
import 'package:bonilla_portal/src/pages/client/pallets/detail/pallets_detail_page.dart';
import 'package:bonilla_portal/src/pages/client/pallets/list/pallets_list_controller.dart';
import 'package:bonilla_portal/src/pages/client/pallets/list/pallets_list_page.dart';
import 'package:bonilla_portal/src/pages/client/transfers/create/reclame/reclame_create_controlles.dart';
import 'package:bonilla_portal/src/pages/client/transfers/create/reclame/reclame_create_page.dart';
import 'package:bonilla_portal/src/pages/client/transfers/create/transfers_create_controller.dart';
import 'package:bonilla_portal/src/pages/client/transfers/create/transfers_create_page.dart';
import 'package:bonilla_portal/src/pages/client/transfers/list/pallet_transfers_history_page.dart';
import 'package:bonilla_portal/src/pages/client/transfers/list/transfers_history_controller.dart';
import 'package:bonilla_portal/src/pages/client/transfers/list/user_transfers_history_page.dart';
import 'package:bonilla_portal/src/provider/push_notifications_provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:bonilla_portal/src/pages/Contact/client_contact_page.dart';
import 'package:bonilla_portal/src/pages/client/categories/client_categories_list_page.dart';
import 'package:bonilla_portal/src/pages/client/favorites/client_favorites_page.dart';
import 'package:bonilla_portal/src/pages/client/sub_subcategories/client_sub_subcategories_page.dart';
import 'package:bonilla_portal/src/pages/client/subcategories/client_subcategories_page.dart';
import 'package:bonilla_portal/src/pages/home/client_home_page.dart';
import 'package:bonilla_portal/src/pages/login/login_page.dart';
import 'package:bonilla_portal/src/pages/register/register_page.dart';
import 'package:bonilla_portal/src/utils/my_colors.dart';
import 'package:bonilla_portal/src/utils/splashScreen.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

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
    runApp(MyApp(pushNotificationsProvider: pushNotificationsProvider));  // Pasa la instancia del provider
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
    return MultiProvider(
      providers: [
        // Aquí definimos todos los providers que vas a necesitar en la aplicación
        ChangeNotifierProvider(create: (_) => PalletsListController()),
        ChangeNotifierProvider(create: (_) => TransfersHistoryController()),
        ChangeNotifierProvider(create: (_) => TransfersCreateController()),
        ChangeNotifierProvider(create: (_) => ReclameCreateController()),
        // Agrega más providers si los necesitas
      ],
      child: MaterialApp(
        title: 'Grupo Bonilla',
        debugShowCheckedModeBanner: false,
        initialRoute: 'splashscreen',
        routes: {
          'splashscreen': (BuildContext context) => const SplashScreen(),
          'login': (BuildContext context) => const LoginPage(),
          'client/home': (BuildContext context) => const ClientHomePage(),
          'user/account': (BuildContext context) => const UserAccountPage(),
          'register': (BuildContext context) => const RegisterPage(),

          'pallets/list': (BuildContext context) => const PalletsListPage(),
          'client/categories/list': (BuildContext context) => const CategoryPage(),
          'client/subcategories/list': (BuildContext context) => const ClientSubcategoriesListPage(),
          'client/subsubcategories/list': (BuildContext context) => const ClientSubSubcategoriesListPage(),
          'user/pallets/list': (BuildContext context) => const PalletsListPage(),
          'user/pallets/detail': (BuildContext context) => const UserPalletsDetailPage(pallet: null),
          'transfers/create': (BuildContext context) => const TransfersCreatePage(),
          'reclame/create': (BuildContext context) => const ReclameCreatePage(),

          'transfers/list': (BuildContext context) => const UserTransfersHistoryPage(),
          'pallet/transfer/history': (BuildContext context) => const PalletTransfersHistoryPage(pallet: null),
          'client/favorites': (BuildContext context) => const ClientFavoritesPage(),
          'client/contact': (BuildContext context) => const ClientContactPage(),
        },
        theme: ThemeData(
          colorScheme: const ColorScheme.light().copyWith(primary: MyColors.secondyColor),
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
      ),
    );
  }

}
