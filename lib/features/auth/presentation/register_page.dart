import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:bonilla_portal/features/auth/presentation/register_notifier.dart';
import 'package:bonilla_portal/core/utils/my_colors.dart';

/// Registro de usuario (MVVM + Riverpod).
class RegisterPage extends ConsumerStatefulWidget {
  const RegisterPage({super.key});

  @override
  ConsumerState<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends ConsumerState<RegisterPage> {
  bool _showPassword = false;

  Future<void> _onRegisterPressed() async {
    final notifier = ref.read(registerNotifierProvider.notifier);
    final result = await notifier.submit(context);
    if (!mounted) return;
    if (result.message.isNotEmpty && !result.isSuccess) {
      Fluttertoast.showToast(msg: result.message);
    }
    if (result.isSuccess) {
      Fluttertoast.showToast(msg: result.message);
      Navigator.pushNamed(context, 'login');
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = ref.watch(registerNotifierProvider);
    final notifier = ref.read(registerNotifierProvider.notifier);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Container(
          width: double.infinity,
          child: Stack(
            children: [
              Positioned(
                top: -80,
                left: -90,
                child: _circle(),
              ),
              const Positioned(
                top: 55,
                left: 30,
                child: Text(
                  'CREAR CUENTA',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                    fontFamily: 'NimbusSans',
                  ),
                ),
              ),
              Positioned(
                top: 41,
                left: -5,
                child: IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
                ),
              ),
              Container(
                margin: const EdgeInsets.only(top: 150),
                child: Column(
                  children: [
                    Container(
                      margin: const EdgeInsets.only(left: 25, right: 25, bottom: 50),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                        boxShadow: [
                          BoxShadow(
                            color: Color.fromRGBO(225, 95, 27, .3),
                            blurRadius: 20,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Column(
                        children: <Widget>[
                          _textFieldVarios(
                            notifier.firstNameController,
                            'Nombres',
                            const Icon(Icons.person),
                          ),
                          _textFieldVarios(
                            notifier.lastNameController,
                            'Apellidos',
                            const Icon(Icons.person_outline),
                          ),
                          _textFieldVarios(
                            notifier.razonSocialController,
                            'Razón Social',
                            const Icon(Icons.business_outlined),
                          ),
                          _textFieldVarios(
                            notifier.documentController,
                            'N° Documento',
                            const Icon(Icons.person),
                          ),
                          _textFieldEmail(notifier.emailController),
                          _textFieldPassword(notifier.passwordController),
                          _textFieldConfirmPassword(notifier.confirmPasswordController),
                          Container(
                            padding: const EdgeInsets.symmetric(vertical: 15),
                            child: Text(
                              'Nota: La contraseña debe tener al menos 6 caracteres.',
                              style: TextStyle(
                                color: MyColors.primarycolor,
                                fontSize: 10,
                                fontWeight: FontWeight.w200,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 17),
                      child: const Text(
                        "Nota: Al registrarse su perfil por defecto será de usuario 'Cliente', si desea un perfil distinto por favor comuniquese con el administrador del sistema.",
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w100,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ),
                    _buttonRegister(vm.isSubmitting),
                    InkWell(
                      onTap: () => Navigator.pushNamed(context, 'login'),
                      child: Text(
                        'Ya tienes cuenta?  Inicia Sesión',
                        style: TextStyle(color: MyColors.secondyColorOpacity),
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _textFieldVarios(
    TextEditingController controllerApp,
    String description,
    Icon icon,
  ) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
      ),
      child: TextFormField(
        controller: controllerApp,
        decoration: InputDecoration(
          hintText: description,
          hintStyle: const TextStyle(color: Colors.grey),
          border: InputBorder.none,
          prefixIcon: icon,
        ),
      ),
    );
  }

  Widget _textFieldEmail(TextEditingController controller) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
      ),
      child: TextFormField(
        controller: controller,
        keyboardType: TextInputType.emailAddress,
        decoration: const InputDecoration(
          hintText: 'Email',
          hintStyle: TextStyle(color: Colors.grey),
          border: InputBorder.none,
          prefixIcon: Icon(Icons.mail_lock),
        ),
      ),
    );
  }

  Widget _textFieldPassword(TextEditingController controller) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
      ),
      child: TextFormField(
        controller: controller,
        obscureText: !_showPassword,
        decoration: InputDecoration(
          hintText: 'Contraseña',
          hintStyle: const TextStyle(color: Colors.grey),
          prefixIcon: const Icon(Icons.lock),
          suffixIcon: IconButton(
            icon: Icon(_showPassword ? Icons.visibility : Icons.visibility_off),
            onPressed: () {
              setState(() {
                _showPassword = !_showPassword;
              });
            },
          ),
          border: InputBorder.none,
        ),
      ),
    );
  }

  Widget _textFieldConfirmPassword(TextEditingController controller) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
      ),
      child: TextFormField(
        controller: controller,
        obscureText: !_showPassword,
        decoration: InputDecoration(
          hintText: 'Confirmar contraseña',
          hintStyle: const TextStyle(color: Colors.grey),
          prefixIcon: const Icon(Icons.lock),
          suffixIcon: IconButton(
            icon: Icon(_showPassword ? Icons.visibility : Icons.visibility_off),
            onPressed: () {
              setState(() {
                _showPassword = !_showPassword;
              });
            },
          ),
          border: InputBorder.none,
        ),
      ),
    );
  }

  Widget _buttonRegister(bool isSubmitting) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 30, vertical: 20),
      child: ElevatedButton(
        onPressed: isSubmitting ? null : _onRegisterPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: MyColors.primarycolor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
          padding: const EdgeInsets.symmetric(vertical: 15),
        ),
        child: const Text('REGISTRARSE'),
      ),
    );
  }

  Widget _circle() {
    return Container(
      width: 300,
      height: 200,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(100),
        color: MyColors.primarycolor,
      ),
    );
  }
}
