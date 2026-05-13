import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'my_colors.dart';

class MyAppBar extends StatefulWidget {
  const MyAppBar({Key? key} ) : super(key: key);

  @override
  State<MyAppBar> createState() => _MyAppBarState();
}

class _MyAppBarState extends State<MyAppBar> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(60.0),
        //preferredSize: Size.fromHeight(140),
        child: AppBar(
          automaticallyImplyLeading: true,
          iconTheme: IconThemeData(color: MyColors.secondyColor, size: 28), // Cambia el color del icono del menú aquí
          backgroundColor: Colors.white,
          actions: [onChangeTextCategory(), _help()],
        ),
      ),
    );
  }


  Widget onChangeTextCategory() {
    return Container(
      width: MediaQuery.of(context).size.width * 0.71,
      padding: EdgeInsets.symmetric(vertical: 8),
      child: TextField(
        //onChanged: _con.onChangeText,
        decoration: InputDecoration(
            filled: false,
            fillColor: Colors.white,
            //fillColor: Color(0xfff6f8fe),
            prefixIcon: Icon(Icons.search_sharp,size: 25, color: Colors.grey.shade400 ,),
            hintText: 'Buscar productos y palabras claves',
            hintStyle: TextStyle(fontSize: 13, color: Colors.grey.shade400 ),
            enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(5),
                borderSide: BorderSide(color: Colors.grey.shade400)),
            focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(5),
                borderSide: BorderSide(color:Colors.grey.shade400)),
            //borderSide: BorderSide(color: Colors.grey[300])),
            contentPadding:  EdgeInsets.all(1)),
      ),
    );
  }

  Widget _help() {
    return IconButton(onPressed: goToContactPage, icon: Icon(Icons.help_outline_outlined),iconSize: 26,);
  }

  /*
  void onChangeText (String text) {
    Duration duration = const Duration(milliseconds: 800);

    if (searchOnStoppedTyping != null) {
      searchOnStoppedTyping.cancel();
      refresh();
    }

    searchOnStoppedTyping = Timer(duration, () {
      productName = text;

      refresh();
      print('TEXTO COMPLETO: $productName');
    });
  }


   */
  void goToContactPage() {
    Navigator.pushNamed(context, 'client/contact');
  }


}
