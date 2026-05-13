import 'package:flutter/material.dart';
import 'package:bonilla_portal/src/utils/shared_pref.dart';
import 'package:video_player/video_player.dart';

import '../models/user.dart';
import '../pages/login/login_page.dart';
import '../provider/users_provider.dart';
import 'myBottomNavigationBar.dart';


class SplashScreen extends StatefulWidget {
  const SplashScreen({Key? key}) : super(key: key);

  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  final SharedPref _sharedPref = SharedPref();
  late VideoPlayerController _controller;
  bool _videoEnded = false; // Variable para controlar si el video ha terminado

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.asset('assets/screenshot/splashgb.mp4')
      ..initialize().then((_) {
        setState(() {});
        _controller.play();
        // Agrega un listener para detectar cuando el video llega al final
        _controller.addListener(() async {
          if (_controller.value.position >= _controller.value.duration && !_videoEnded) {
            // Marca el video como terminado y valida si se ha sido logeado anteriormente y le envia al HomePage()
            User user = User.fromJson(await _sharedPref.read('user') ?? {});
            print('pagina del screen');
            print('Usuario: ${user.toJson()}');
            var userData = await _sharedPref.read('user');
            if (userData != null) {
              // Si hay datos del usuario, redirigir a la pantalla principal
              User user = User.fromJson(userData);
              Navigator.pushNamedAndRemoveUntil(context, 'client/home', (route) => false);
            }
          else
            {
              // Si no hay datos del usuario, mantener la pantalla de login
              print('No hay un usuario logueado');
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(builder: (context) => LoginPage()),
              );
            }
          }
        });
      });
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      child: Scaffold(
        backgroundColor: Colors.white,
          body: Center(
            child: _controller.value.isInitialized
                ? AspectRatio(
              aspectRatio: _controller.value.aspectRatio,
              child: VideoPlayer(_controller),
            )
                : Container(), // En lugar de CircularProgressIndicator(), usa un Container vacío o cualquier otro widget que desees mostrar mientras se carga el video.
          )

      ),
    );
  }

  @override
  void dispose() {
    super.dispose();
    _controller.dispose();
  }
}