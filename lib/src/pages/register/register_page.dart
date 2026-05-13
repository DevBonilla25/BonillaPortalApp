
import 'package:email_validator/email_validator.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import 'package:bonilla_portal/src/pages/register/register_controller.dart';
import 'package:bonilla_portal/src/utils/my_colors.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({Key? key}) : super(key: key);

  @override
  _RegisterPageState createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final RegisterController _con = RegisterController();
  bool _showPassword = false;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();

    SchedulerBinding.instance.addPostFrameCallback((timeStamp) {
      _con.init(context, refresh);
    });
  }

  @override
  Widget build(BuildContext context) {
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
                  child: _circle()
              ),
              Positioned(
                child: _textRegister(),
                top: 55,
                left: 30,
              ),
              Positioned(
                child: _iconBack(),
                top: 41,
                left: -5,
              ),
              Container(
                margin: EdgeInsets.only(top: 150),
                child: Column(
                  children: [
                    Container(
                      //margin: EdgeInsets.symmetric(horizontal: 25, vertical: 150),
                      margin: EdgeInsets.only(left: 25, right: 25, bottom: 50 ),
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
                          _textFieldVarios(_con.userNameController, 'Nombres', Icon(Icons.person)),
                          _textFieldVarios(_con.lastnameController, 'Apellidos', Icon(Icons.person_outline)),
                          _textFieldVarios(_con.razonSocialController, 'Razón Social', Icon(Icons.business_outlined)),
                          //_dropDownCategories(_con.documents),
                          _textFieldVarios(_con.numDocumentController, 'N° Documento', Icon(Icons.person)),
                          _textFieldEmail(),
                          //_dropDownCategories(_con.documents),
                          _textFieldPassword(),
                          _textFieldConfirmPassword(),
                          Container(
                            padding: EdgeInsets.symmetric( vertical: 15),
                            child: Text("Nota: La contraseña debe tener al menos 6 caracteres.",
                              style: TextStyle(color: MyColors.primarycolor, fontSize: 10, fontWeight: FontWeight.w200, ),),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 17),
                      child: Text("Nota: Al registrarse su perfil por defecto será de usuario 'Cliente', si desea un perfil distinto por favor comuniquese con el administrador del sistema.",
                        style: TextStyle(fontSize: 9, fontWeight: FontWeight.w100, fontStyle: FontStyle.italic),),
                    ),
                    _buttonRegister(),
                    InkWell( onTap: (){}, child: Text("Ya tienes cuenta?  Inicia Sesión", style: TextStyle(color: MyColors.secondyColorOpacity),)),
                    SizedBox(height: 20,),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      //bottomNavigationBar: _buttonRegister(),
    );
  }

  Widget _imageUser() {
    return CircleAvatar(
      backgroundImage: AssetImage('assets/img/user_profile_2.png'),
      radius: 60,
      backgroundColor: Colors.grey[200],
    );
  }

  Widget _iconBack() {
    return IconButton(
        onPressed: _con.back,
        icon: Icon(Icons.arrow_back_ios, color: Colors.white)
    );
  }

  Widget _textRegister() {
    return Text(
        'CREAR CUENTA',
        style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 18,
            fontFamily: 'NimbusSans'
        )
    );
  }

  Widget _textFieldVarios(TextEditingController controllerApp, String description, Icon icon) {
    return Container(
      padding: EdgeInsets.all(10),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
      ),
      child: TextFormField(
        controller: controllerApp,
        validator: (value) {
          if (value == null || value.isEmpty) {
            return ' Este campo es Obligatorio';
          }
          return null;
        },
        decoration:  InputDecoration(
            hintText: description,
            //hintText: "Email or Phone number",
            hintStyle: TextStyle(color: Colors.grey),
            border: InputBorder.none,
            prefixIcon: icon,
        ),
      ),
    );
  }

  /*
  Widget _dropDownCategories(List<Document> documents) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 33),
      child: Material(
        elevation: 2.0,
        color: Colors.white,
        borderRadius: BorderRadius.all(Radius.circular(5)),
        child: Container(
          padding: EdgeInsets.all(10),
          child: Column(
            children: [
              Row(
                children: [
                  Icon(
                    Icons.search,
                    color: MyColors.primarycolor,
                  ),
                  SizedBox(width: 15),
                  Text(
                    'Categorias',
                    style: TextStyle(
                        color: Colors.grey,
                        fontSize: 16
                    ),
                  )
                ],
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: DropdownButton(
                  underline: Container(
                    alignment: Alignment.centerRight,
                    child: Icon(
                      Icons.arrow_drop_down_circle,
                      color: MyColors.primarycolor,
                    ),
                  ),
                  elevation: 3,
                  isExpanded: true,
                  hint: Text(
                    'Seleccionar categoria',
                    style: TextStyle(
                        color: Colors.grey,
                        fontSize: 16
                    ),
                  ),
                  items: _dropDownItems(documents),
                  value: _con.id,
                  onChanged: (option) {
                    setState(() {
                      print('Categoria seleccionda $option');
                      _con.id = option; // ESTABLECIENDO EL VALOR SELECCIONADO
                    });
                  },
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  List<DropdownMenuItem<String>> _dropDownItems(List<Document> documents) {
    List<DropdownMenuItem<String>> list = [];
    documents.forEach((document) {
      list.add(DropdownMenuItem(
        child: Text(document.name),
        value: document.id,
      ));
    });

    return list;
  }

   */

  Widget _textFieldEmail() {
    return Container(
      padding: EdgeInsets.all(10),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
      ),
      child: TextFormField(
        controller: _con.emailController,
        validator: (value) {
          if (!EmailValidator.validate(value ?? '')) {
            return 'Correo Invalido!';
          }
          return null;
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
    );
  }

  Widget _textFieldPassword() {
    return Container(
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
          hintText: "Contraseña",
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
    );
  }

  Widget _textFieldConfirmPassword() {
    return Container(
      padding: EdgeInsets.all(10),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
      ),
      child: TextFormField(
        controller: _con.confirmPassswordController,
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
          hintText: "Confirmar contraseña",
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
    );
  }



  Widget _buttonRegister() {
    return Container(
      width: double.infinity,
      margin: EdgeInsets.symmetric(horizontal: 30, vertical: 20),
      child: ElevatedButton(
        onPressed: _con.register,
        child: Text('REGISTRARSE'),
        style: ElevatedButton.styleFrom(
            backgroundColor: MyColors.primarycolor,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(30)
            ),
            padding: EdgeInsets.symmetric(vertical: 15)
        ),
      ),
    );
  }

  Widget _circle() {
    return Container(
      width: 300,
      height: 200,
      decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(100),
          color: MyColors.primarycolor
      ),
    );
  }

  void refresh() {
    setState(() {});
  }
}
