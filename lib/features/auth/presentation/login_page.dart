import 'package:animate_do/animate_do.dart';
import 'package:email_validator/email_validator.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:bonilla_portal/features/auth/presentation/login_notifier.dart';
import 'package:bonilla_portal/core/navigation/pallets_hub_routes.dart';
import 'package:bonilla_portal/core/utils/my_colors.dart';

/// Pantalla de login (MVVM + Riverpod): UI y navegación; estado en [LoginNotifier].
class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  bool _showPassword = false;

  @override
  void initState() {
    super.initState();
    SchedulerBinding.instance.addPostFrameCallback((_) => _afterFirstLayout());
  }

  Future<void> _afterFirstLayout() async {
    final notifier = ref.read(loginNotifierProvider.notifier);
    final goHome = await notifier.bootstrap();
    if (!mounted) return;
    if (goHome) {
      Navigator.pushNamedAndRemoveUntil(
        context,
        PalletsHubRoutes.hub,
        (route) => false,
      );
    }
  }

  Future<void> _onLoginPressed() async {
    final notifier = ref.read(loginNotifierProvider.notifier);
    final result = await notifier.submit(context);
    if (!mounted) return;
    if (result.isSuccess) {
      Fluttertoast.showToast(msg: ' Bienvenido ${result.welcomeName}!');
      Navigator.pushNamedAndRemoveUntil(
        context,
        PalletsHubRoutes.hub,
        (route) => false,
      );
    } else if (result.errorMessage.isNotEmpty) {
      Fluttertoast.showToast(msg: result.errorMessage);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(loginNotifierProvider);
    final notifier = ref.read(loginNotifierProvider.notifier);

    return Stack(
      children: [
        Scaffold(body: _loginBody(context, notifier)),
        if (state)
          Positioned.fill(
            child: Container(
              color: Colors.black26,
              child: Center(
                child: CircularProgressIndicator(
                  backgroundColor: MyColors.primarycolor,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    MyColors.secondyColor,
                  ),
                  strokeWidth: 8,
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _loginBody(BuildContext context, LoginNotifier notifier) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          colors: [
            Colors.orange.shade900,
            Colors.orange.shade800,
            Colors.orange.shade400,
            Colors.white,
          ],
        ),
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const SizedBox(height: 60),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  FadeInUp(
                    duration: const Duration(milliseconds: 1000),
                    child: const Text(
                      'Portal Bonilla',
                      style: TextStyle(color: Colors.white, fontSize: 40),
                    ),
                  ),
                  const SizedBox(height: 10),
                  FadeInUp(
                    duration: const Duration(milliseconds: 1200),
                    child: Text(
                      'Colaboradores!',
                      style: TextStyle(color: Colors.grey[100], fontSize: 18),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(60),
                  topRight: Radius.circular(60),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(30),
                child: Column(
                  children: <Widget>[
                    FadeInUp(
                      duration: const Duration(milliseconds: 1300),
                      child: Image.asset(
                        'assets/img/icono_mascota.png',
                        width: 150,
                        height: 150,
                      ),
                    ),
                    const SizedBox(height: 20),
                    FadeInUp(
                      duration: const Duration(milliseconds: 1500),
                      child: Text(
                        'Todo nuestro equipo conectado!',
                        style: TextStyle(
                          color: MyColors.secondyColor,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    const SizedBox(height: 60),
                    FadeInUp(
                      duration: const Duration(milliseconds: 1400),
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                          boxShadow: const [
                            BoxShadow(
                              color: Color.fromRGBO(225, 95, 27, .3),
                              blurRadius: 20,
                              offset: Offset(0, 10),
                            ),
                          ],
                        ),
                        child: Column(
                          children: <Widget>[
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                border: Border(
                                  bottom: BorderSide(
                                    color: Colors.grey.shade200,
                                  ),
                                ),
                              ),
                              child: TextFormField(
                                controller: notifier.emailController,
                                validator: (value) {
                                  if (!EmailValidator.validate(value ?? '')) {
                                    return 'Correo Invalido!';
                                  }
                                  return null;
                                },
                                decoration: const InputDecoration(
                                  hintText: 'Email',
                                  hintStyle: TextStyle(color: Colors.grey),
                                  border: InputBorder.none,
                                  prefixIcon: Icon(Icons.mail_lock),
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                border: Border(
                                  bottom: BorderSide(
                                    color: Colors.grey.shade200,
                                  ),
                                ),
                              ),
                              child: TextFormField(
                                controller: notifier.passwordController,
                                obscureText: !_showPassword,
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return 'Ingrese su Contraseña';
                                  }
                                  if (value.length < 6) {
                                    return 'La Contraseña debe ser de 6 Caracteres';
                                  }
                                  return null;
                                },
                                decoration: InputDecoration(
                                  hintText: 'Password',
                                  hintStyle: const TextStyle(
                                    color: Colors.grey,
                                  ),
                                  prefixIcon: const Icon(Icons.lock),
                                  suffixIcon: IconButton(
                                    icon: Icon(
                                      _showPassword
                                          ? Icons.visibility
                                          : Icons.visibility_off,
                                    ),
                                    onPressed: () {
                                      setState(() {
                                        _showPassword = !_showPassword;
                                      });
                                    },
                                  ),
                                  border: InputBorder.none,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    const SizedBox(height: 40),
                    FadeInUp(
                      duration: const Duration(milliseconds: 1600),
                      child: MaterialButton(
                        onPressed: _onLoginPressed,
                        height: 50,
                        color: MyColors.secondyColor,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(50),
                        ),
                        child: const Center(
                          child: Text(
                            'Login',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 50),
                    FadeInUp(
                      duration: const Duration(milliseconds: 1700),
                      child: InkWell(
                        onTap: () => Navigator.pushNamed(context, 'register'),
                        child: Text(
                          'No tienes cuenta?  Regístrate',
                          style: TextStyle(color: MyColors.secondyColorOpacity),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
