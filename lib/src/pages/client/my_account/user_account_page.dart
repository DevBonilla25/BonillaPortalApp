import 'package:bonilla_portal/src/pages/client/my_account/user_account_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:bonilla_portal/src/pages/register/register_controller.dart';
import 'package:bonilla_portal/src/utils/my_colors.dart';



class UserAccountPage extends StatefulWidget {
  const UserAccountPage({Key? key}) : super(key: key);

  @override
  _UserAccountPageState createState() => _UserAccountPageState();
}

class _UserAccountPageState extends State<UserAccountPage> {

  UserAccountController _con = new UserAccountController();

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
      appBar: AppBar(
        title: Text('Mi Cuenta'),
      ),
      body: Container(
        width: double.infinity,
        child: SingleChildScrollView(
          child: Column(
            children: [
              SizedBox(height: 50),
              _imageUser(),
              SizedBox(height: 30),
              _textFieldName(),
              _textFieldLastName(),
              _textFieldDocumento(),
              _buttonChangePassword()
            ],
          ),
        )
      ),
      //bottomNavigationBar: _buttonLogin(),
    );
  }

  Widget _imageUser() {
    return GestureDetector(
      //onTap: _con.showAlertDialog,
      child: Image.asset('assets/img/avatar.png', height: 100,),
      /*
      child: CircleAvatar(
        backgroundImage: _con.imageFile != null
            ? FileImage(_con.imageFile)
            : _con.user?.image != null
              ? NetworkImage(_con.user?.image)
              : AssetImage('assets/img/user_profile_2.png'),
        radius: 60,
        backgroundColor: Colors.grey[200],
      ),

       */
    );
  }

  Widget _textFieldName() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 25, vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Icon(Icons.person, color: MyColors.primarycolor,),
          SizedBox(width: 12,),
          Text(
            'Nombres: ',
            style:  TextStyle(
                fontSize: 16,
                color: MyColors.secondyColor,
                fontWeight: FontWeight.bold),
            maxLines: 1,
          ),Text(
            ' ${_con.user?.nombres ?? ''} ${_con.user?.apellidos ?? ''}',
            style:  TextStyle(
                fontSize: 16,
                color: MyColors.secondyColorOpacity,
                fontStyle: FontStyle.italic,
                fontWeight: FontWeight.normal),
            maxLines: 1,
          ),
        ],
      ),
    );
  }

  Widget _textFieldLastName() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 25, vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Icon(Icons.email, color: MyColors.primarycolor,),
          SizedBox(width: 12,),
          Text(
            'Correo: ',
            style:  TextStyle(
                fontSize: 16,
                color: MyColors.secondyColor,
                fontWeight: FontWeight.bold),
            maxLines: 1,
          ),Text(
            ' ${_con.user?.email ?? ''}',
            style:  TextStyle(
                fontSize: 16,
                color: MyColors.secondyColorOpacity,
                fontStyle: FontStyle.italic,
                fontWeight: FontWeight.normal),
            maxLines: 1,
          ),
        ],
      ),
    );
  }

  Widget _textFieldDocumento() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 25, vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Icon(Icons.pending_actions, color: MyColors.primarycolor,),
          SizedBox(width: 12,),
          Text(
            'Documento: ',
            style:  TextStyle(
                fontSize: 16,
                color: MyColors.secondyColor,
                fontWeight: FontWeight.bold),
            maxLines: 1,
          ),Text(
            ' ${_con.user?.userName ?? ''}',
            style:  TextStyle(
                fontSize: 16,
                color: MyColors.secondyColorOpacity,
                fontStyle: FontStyle.italic,
                fontWeight: FontWeight.normal),
            maxLines: 1,
          ),
        ],
      ),
    );
  }


  Widget _buttonChangePassword() {
    return Container(
      width: double.infinity,
      margin: EdgeInsets.symmetric(horizontal: 50, vertical: 30),
      child: ElevatedButton(
        onPressed: (){},
        //onPressed: _con.isEnable ? _con.changePassword : null,
        //onPressed: _con.isEnable ? _con.update : null,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.change_circle_outlined),
            SizedBox(width: 10,),
            Text('Cambiar Contraseña'),
          ],
        ),
        style: ElevatedButton.styleFrom(
            backgroundColor: MyColors.primarycolor,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(30)
            ),
            padding: EdgeInsets.symmetric(vertical: 10)
        ),
      ),
    );
  }


  void refresh() {
    setState(() {

    });
  }
}
