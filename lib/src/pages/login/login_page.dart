import 'dart:async';

import 'package:animate_do/animate_do.dart';
import 'package:email_validator/email_validator.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:lottie/lottie.dart';

import '../../utils/my_colors.dart';
import '../../utils/my_snackbar.dart';
import 'login_controller.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({Key key}) : super(key: key);

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {

  //bool isLoading = false;
  //Timer timer;
  bool _showPassword = false;

  final LoginController _con = LoginController();
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    //startLoading(); // Inicia el proceso de carga
    SchedulerBinding.instance.addPostFrameCallback((timeStamp) {
      _con.init(context);
    });
  }
  /*
  void startLoading() {
    setState(() {
      isLoading = true; // Establece isLoading en true para mostrar el CircularProgressIndicator
    });

    // Simulando un proceso de carga con un Timer
    timer = Timer(Duration(seconds: 10), () {
      setState(() {
        isLoading = false; // Establece isLoading en false para detener el CircularProgressIndicator
      });
    });
  }

  @override
  void dispose() {
    timer.cancel(); // Cancela el Timer cuando se dispose el widget para evitar fugas de memoria
    super.dispose();
  }

   */


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _login(),
    );
  }


// String --->  _name  <--- ; la raya abajo significa que la clase
// es privada  ; caso contrario es publica

  Widget _lottieAnimation() {
    return Container(
      margin: EdgeInsets.only(
          top: 150,
          bottom: MediaQuery.of(context).size.height * 0.07
      ),
      child: Lottie.asset(
        'assets/json/delivery.json',
        width: 350,
        height: 200,
        fit: BoxFit.fill
      ),
    );
    
    
  }

  Widget _textDontHaveAccount() {
    return  FadeInUp(duration: Duration(milliseconds: 1700),
        child: InkWell( onTap: _con.goToRegisterPage,
            child: Text("No tienes cuenta?  Regístrate", style: TextStyle(color: Colors.grey),)));
  }

  Widget _buttonLogin() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 50, vertical: 30),
      child: ElevatedButton(
          onPressed: _con.login,
          child: const Text('INGRESAR'),
        style: ElevatedButton.styleFrom(
          primary: MyColors.primarycolor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30)
          ),
          padding: const EdgeInsets.symmetric(vertical: 15)
        ),
      ),
    );
  }


  Widget _imageLogo() {
    return Container(
      child: Image.asset(
        'assets/img/icono_mascota.png',
        width: 150,
        height: 150,
        // width: 350,
        // height: 200,
      ),
    );
  }


  // Diseños cosneguido en internet LOGIN

  Widget _login() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          colors: [
            Colors.orange.shade900,
            Colors.orange.shade800,
            Colors.orange.shade400,
            Colors.white
          ],
        ),
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            SizedBox(height: 60,),
            Padding(
              padding: EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  FadeInUp(duration: Duration(milliseconds: 1000), child: Text("Portal Bonilla", style: TextStyle(color: Colors.white, fontSize: 40),)),
                  //FadeInUp(duration: Duration(milliseconds: 1000), child: Text("Login", style: TextStyle(color: Colors.white, fontSize: 40),)),
                  SizedBox(height: 10,),
                  FadeInUp(duration: Duration(milliseconds: 1200), child: Text("Colaboradores!", style: TextStyle(color: Colors.grey[100], fontSize: 18),)),
                  //FadeInUp(duration: Duration(milliseconds: 1300), child: Text("Welcome Back", style: TextStyle(color: Colors.white, fontSize: 18),)),
                ],
              ),
            ),
            SizedBox(height: 20),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(topLeft: Radius.circular(60), topRight: Radius.circular(60)),
              ),
              child: Padding(
                padding: EdgeInsets.all(30),
                child: Column(
                  children: <Widget>[
                    FadeInUp(duration: Duration(milliseconds: 1300), child: _imageLogo()),
                    SizedBox(height: 20,),
                    FadeInUp(duration: Duration(milliseconds: 1500), child: Text("Todo nuestro equipo conectado!",
                      style: TextStyle(color: MyColors.secondyColor,fontSize: 14),)),
                    SizedBox(height: 60,),

                    FadeInUp(duration: Duration(milliseconds: 1400), child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                        boxShadow: [BoxShadow(
                          color: Color.fromRGBO(225, 95, 27, .3),
                          blurRadius: 20,
                          offset: Offset(0, 10),
                        )],
                      ),
                      child: Column(
                        children: <Widget>[
                          Container(
                            padding: EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
                            ),
                            child: TextFormField(
                              controller: _con.emailController,
                              //keyboardType: TextInputType.emailAddress,
                              /*  onChanged: (value) =>
                                        registerProvider.correo = value, */
                              validator: (value) {
                                if (!EmailValidator.validate(value ?? '')) {
                                  return 'Correo Invalido!';
                                }
                              },
                              decoration: const InputDecoration(
                                hintText: "Email",
                                //hintText: "Email or Phone number",
                                hintStyle: TextStyle(color: Colors.grey),
                                border: InputBorder.none,
                                  prefixIcon: Icon(
                                    Icons.mail_lock,
                                  )
                              ),
                            ),
                          ),
                          Container(
                            padding: EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
                            ),
                            child: TextFormField(
                              controller: _con.passwordController,
                            obscureText: !_showPassword, // Usa el valor negado para mostrar o ocultar la contraseña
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
                              hintText: "Password",
                              hintStyle: TextStyle(color: Colors.grey),
                              prefixIcon: Icon(Icons.lock),
                              suffixIcon: IconButton(
                                icon: Icon(_showPassword ? Icons.visibility : Icons.visibility_off),
                                onPressed: () {
                                  setState(() {
                                    _showPassword = !_showPassword; // Cambia el estado para mostrar u ocultar la contraseña
                                  });
                                },
                              ),
                              border: InputBorder.none,
                            ),
                          ),



                    ),
                        ],
                      ),
                    )),
                    SizedBox(height: 20,),
                    //FadeInUp(duration: Duration(milliseconds: 1500), child: Text("Forgot Password?", style: TextStyle(color: Colors.grey),)),
                    SizedBox(height: 40,),
                    FadeInUp(duration: Duration(milliseconds: 1600), child: MaterialButton(
                      onPressed: _con.login,
                      height: 50,
                      color: MyColors.secondyColor,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(50),
                      ),
                      child: Center(
                        child: Text("Login", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),),
                      ),
                    )),
                    SizedBox(height: 50,),
                    FadeInUp(duration: Duration(milliseconds: 1700), child: InkWell( onTap: _con.goToRegisterPage, child: Text("No tienes cuenta?  Regístrate", style: TextStyle(color: MyColors.secondyColorOpacity),))),
                    //FadeInUp(duration: Duration(milliseconds: 1700), child: InkWell( onTap: _con.goToRegisterPage, child: Text("No tienes cuenta?  Regístrate", style: TextStyle(color: Colors.grey),))),
                    //SizedBox(height: 30,),
                    /*
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: FadeInUp(duration: Duration(milliseconds: 1800), child: MaterialButton(
                          onPressed: (){},
                          height: 50,
                          color: Colors.blue,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(50),
                          ),
                          child: Center(
                            child: Text("Facebook", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),),
                          ),
                        )),
                      ),
                      SizedBox(width: 30,),
                      Expanded(
                        child: FadeInUp(duration: Duration(milliseconds: 1900), child: MaterialButton(
                          onPressed: () {},
                          height: 50,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(50),
                          ),
                          color: Colors.black,
                          child: Center(
                            child: Text("Github", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),),
                          ),
                        )),
                      ),
                    ],
                  ),

                   */
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }


Widget _login2() {
    return SingleChildScrollView(
      child: Container(
        child: Column(
          children: <Widget>[
            Container(
              height: 400,
              decoration: BoxDecoration(
                  image: DecorationImage(
                      image: AssetImage('assets/images/background.png'),
                      fit: BoxFit.fill
                  )
              ),
              child: Stack(
                children: <Widget>[
                  Positioned(
                    left: 30,
                    width: 80,
                    height: 200,
                    child: FadeInUp(duration: Duration(seconds: 1), child: Container(
                      decoration: BoxDecoration(
                          image: DecorationImage(
                              image: AssetImage('assets/images/light-1.png')
                          )
                      ),
                    )),
                  ),
                  Positioned(
                    left: 140,
                    width: 80,
                    height: 150,
                    child: FadeInUp(duration: Duration(milliseconds: 1200), child: Container(
                      decoration: BoxDecoration(
                          image: DecorationImage(
                              image: AssetImage('assets/images/light-2.png')
                          )
                      ),
                    )),
                  ),
                  Positioned(
                    right: 40,
                    top: 40,
                    width: 80,
                    height: 150,
                    child: FadeInUp(duration: Duration(milliseconds: 1300), child: Container(
                      decoration: BoxDecoration(
                          image: DecorationImage(
                              image: AssetImage('assets/images/clock.png')
                          )
                      ),
                    )),
                  ),
                  Positioned(
                    child: FadeInUp(duration: Duration(milliseconds: 1600), child: Container(
                      margin: EdgeInsets.only(top: 50),
                      child: Center(
                        child: Text("Login", style: TextStyle(color: Colors.white, fontSize: 40, fontWeight: FontWeight.bold),),
                      ),
                    )),
                  )
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.all(30.0),
              child: Column(
                children: <Widget>[
                  FadeInUp(duration: Duration(milliseconds: 1800), child: Container(
                    padding: EdgeInsets.all(5),
                    decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Color.fromRGBO(143, 148, 251, 1)),
                        boxShadow: [
                          BoxShadow(
                              color: Color.fromRGBO(143, 148, 251, .2),
                              blurRadius: 20.0,
                              offset: Offset(0, 10)
                          )
                        ]
                    ),
                    child: Column(
                      children: <Widget>[
                        Container(
                          padding: EdgeInsets.all(8.0),
                          decoration: BoxDecoration(
                              border: Border(bottom: BorderSide(color:  Color.fromRGBO(143, 148, 251, 1)))
                          ),
                          child: TextField(
                            decoration: InputDecoration(
                                border: InputBorder.none,
                                hintText: "Email or Phone number",
                                hintStyle: TextStyle(color: Colors.grey[700])
                            ),
                          ),
                        ),
                        Container(
                          padding: EdgeInsets.all(8.0),
                          child: TextField(
                            obscureText: true,
                            decoration: InputDecoration(
                                border: InputBorder.none,
                                hintText: "Password",
                                hintStyle: TextStyle(color: Colors.grey[700])
                            ),
                          ),
                        )
                      ],
                    ),
                  )),
                  SizedBox(height: 30,),
                  FadeInUp(duration: Duration(milliseconds: 1900), child: Container(
                    height: 50,
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        gradient: LinearGradient(
                            colors: [
                              Color.fromRGBO(143, 148, 251, 1),
                              Color.fromRGBO(143, 148, 251, .6),
                            ]
                        )
                    ),
                    child: Center(
                      child: Text("Login", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),),
                    ),
                  )),
                  SizedBox(height: 70,),
                  FadeInUp(duration: Duration(milliseconds: 2000), child: Text("Forgot Password?", style: TextStyle(color: Color.fromRGBO(143, 148, 251, 1)),)),
                ],
              ),
            )
          ],
        ),
      ),
    );
}


}
