import 'package:flutter/material.dart';

class ClientContactPage extends StatefulWidget {
  const ClientContactPage({Key? key}) : super(key: key);

  @override
  State<ClientContactPage> createState() => _ClientContactPageState();
}

class _ClientContactPageState extends State<ClientContactPage> {

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          title: const Text('Contáctanos'),
        ),
        body: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Image.asset('assets/images/background.png'),
            Text('Soporte aplicación'),
            Text('soporteapp@grupobonilla.com.ec'),
            Text('+593987654321'),
            SizedBox(height: 20,),
            Text('Soporte crédito'),
            Text('credito.app@grupobonilla.com.ec'),
            Text('+593987654321'),
            SizedBox(height: 50),


          ],
        )
    );
  }

    void refresh() {
      setState(() {});
    }

  }

