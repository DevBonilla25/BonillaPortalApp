import 'dart:ui';

import 'package:bonilla_portal/src/pages/client/transfers/detail/transfer_detail_controller.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:bonilla_portal/src/models/transfer.dart';
import 'package:intl/intl.dart';
import '../../../../api/environment.dart';
import '../../../../models/pallet.dart';
import '../../../../utils/my_colors.dart';
import '../../../../widgets/loading_text_widget.dart';

class TransfersDetailPage extends StatefulWidget {
  final Transfer transfer;

  TransfersDetailPage({Key? key, required this.transfer}) : super(key: key);

  @override
  _TransfersDetailPageState createState() => _TransfersDetailPageState();
}

class _TransfersDetailPageState extends State<TransfersDetailPage> {
  TransfersDetailController _con = TransfersDetailController();
  bool isLoading = true;


  @override
  void initState() {
    super.initState();
      SchedulerBinding.instance.addPostFrameCallback((timeStamp) async {
      _con.init(context, refresh);
      _con.setTransferById(widget.transfer);
      await _con.fetchTransferById();
      if (!mounted) return;
      setState(() {
        isLoading = false;
      });
      refresh();
    });
  }



  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MyColors.secondyColor,
      body: SingleChildScrollView(
        child: Container(
          color: MyColors.secondyColor,
          child: Column(
            children: [
              _backAndTitle(),
              Container(
                height: MediaQuery.of(context).size.height * 0.805,
                margin: EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.all(Radius.circular(30)),
                ),
                child: isLoading
                    ? Center(
                  child: Center(child: Column(mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      LoadingTextWidget(text: "Detalle de Transferencia..", fontSize: 18,),
                    ],
                  )
                  ))
                    : _cardInfoTransfer(_con.transfer),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: Container(
        child: Container(
          color: MyColors.secondyColor,
          padding: EdgeInsets.symmetric(horizontal: 15, vertical: 15),
          height: MediaQuery.of(context).size.height * 0.09,
          child: _botonesDeProcesos(_con.transfer),
        ),
      ),
    );

  }

  Widget _viewTransferPhoto() {
    /*
    //Estas lineas comentadas sirven para obtener y mostrar la imagen que se sube al servidor de ASP.NET DE MANERA LOCAL
    // Construir la URL de la imagen
    String baseUrl = Environment.apiBonillaPortal; // Asegúrate de que esto esté correctamente definido
    String folder = '/thumbnails/';
    String fotoUrl;
    if (_con.transfer.foto != null  && _con.transfer.foto.isNotEmpty) {
      fotoUrl = baseUrl + folder + _con.transfer.foto; // Concatenar la URL
    }

     */

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8), // Radio de los bordes, opcional
      ),
      child: SizedBox(
        width: double.infinity,
        height: 200,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(10), // Aplicar el mismo radio aquí
          child: FadeInImage(
            image: (_con.transfer.foto != null && _con.transfer.foto!.isNotEmpty)
                ? NetworkImage(_con.transfer.foto!)
                : AssetImage('assets/img/no-image.png') as ImageProvider,
            fit: BoxFit.contain,
            fadeInDuration: Duration(milliseconds: 50),
            //PLACEHOLDER se muestra mientras se carga la imagen final (la que decide el condicional) y luego desaparece.
            placeholder: AssetImage('assets/img/no-image.png'),
            //Aseguramos que, en caso de un error de carga, se muestre la imagen predeterminada en lugar de un texto o un error gráfico.
            imageErrorBuilder: (context, error, stackTrace) {
              // Cuando ocurre un error, muestra una imagen predeterminada
              return Image.asset('assets/img/no-image.png', fit: BoxFit.contain);
            },
          ),
          /*
          FadeInImage(
            image: fotoUrl != null && fotoUrl.isNotEmpty
                ? NetworkImage(fotoUrl) // Usar la URL construida
                : AssetImage('assets/img/no-image.png'), // Asegúrate de hacer el cast
            fit: BoxFit.cover,
            fadeInDuration: Duration(milliseconds: 50),
            placeholder: AssetImage('assets/img/no-image.png'),
          ),

           */
        ),
      ),
    );
  }



  Widget _cardInfoTransfer(Transfer transfer) {
    return SingleChildScrollView(
      child: Column(
        children: [
          Container(
            //margin: EdgeInsets.symmetric(horizontal: 8),
            decoration: BoxDecoration(
              //color: Color(0xFFEDECF2),
                borderRadius: BorderRadius.all(Radius.circular(30))
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Container(
                      width: MediaQuery.of(context).size.width * 0.35,
                      height: 100,
                      padding: EdgeInsets.all(20),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(15),
                        child: FadeInImage(
                          image: (_con.transfer.fotoFile != null && _con.transfer.fotoFile!.isNotEmpty)
                              ? NetworkImage(_con.transfer.fotoFile!)
                              : AssetImage('assets/img/pallet.png') as ImageProvider,
                          fit: BoxFit.contain,
                          fadeInDuration: Duration(milliseconds: 50),
                          //placeholder: AssetImage('assets/img/no-image.png'),
                          placeholder: AssetImage('assets/img/pallet.png'),
                        ),
                      ),
                    ),
                    //Image.asset('assets/img/pallet.png', width: 30, height:30),
                    Container(
                      padding: EdgeInsets.all(0),//color: Colors.green,
                      child: Column( mainAxisAlignment: MainAxisAlignment.spaceAround,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildTextInfTransf('ID: ', _con.transfer.codigoInterno ?? ''),
                          Row( children: [
                            _buildTextInfTransf('Estado:     ', ''),
                            _buttonPorRecibir(),
                          ],
                          )
                        ], ),
                    )
                  ],
                ),
                Container(
                  padding: EdgeInsets.symmetric(vertical: 0, horizontal: 10),
                  //color: Colors.green,
                  child: Column( crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      //_buildTextInfTransf('Foto de transferencia: ', _con.transfer.foto),
                      _viewTransferPhoto(),
                      SizedBox(height: 10,),
                      //_buildTextInfTransf('Id envía Usuario: ', _con.transfer.idUserEnvia),
                      _buildTextInfTransf('Envia Usuario: ', _con.transfer.nombreUserEnvia ?? ''),
                      _buildDateText('Fecha Envío: ', _con.transfer.fechaEnvio),
                      //_buildTextInfTransf('Id Recibe Usuario: ', _con.transfer.idUserRecibe),
                      _buildTextInfTransf('Recibe Usuario: ', _con.transfer.nombreUserRecibe ?? _con.transfer.idUserRecibe),
                      _buildDateText('Fecha Recibido: ', _con.transfer.fechaRecibo),
                      _buildDateText('Fecha Rechazado: ', _con.transfer.fechaRechazo),
                      _buildDateText('Fecha Anulado: ', _con.transfer.fechaAnulado),
                      _buildTextInfTransf('Palets Transferidos: ', ''),
                      _listPalets(transfer.palets ?? []),
                      SizedBox(height: 15,),
                      _buildTextInfTransf('Observaciones: ' , ''),
                      _textFieldObservaciones(),
                      _standartPallet(),
                    ],),
                ),
              ],
            ),
          ),

        ],
      ),
    );
  }


  void _alertConfirm( String title, String content, Function onPress, String textButton) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(title),
          content: Text(content,
              style: TextStyle(color: Colors.black45, fontSize: 15, wordSpacing: 1.5)
          ),
          actionsAlignment: MainAxisAlignment.spaceEvenly,
          actions: <Widget>[
            MaterialButton(
              color: MyColors.primarycolor,
              onPressed: () {
                // Cancelar la acción y cerrar el cuadro de diálogo
                Navigator.pop(context);
              },
              child: Text('Cancelar', style: TextStyle(color: Colors.white),),
            ),
            MaterialButton(
              color: MyColors.secondyColor,
              onPressed: () {
                // Ejecutar la función de transferencia y mantener el showDialog hasta que se procese
                Navigator.pop(context); // Cerrar el cuadro de confirmación
                onPress(); // Llamar a la función de envío
              },
              child: Text(textButton, style: TextStyle(color: Colors.white),),
            ),
          ],
        );
      },
    );
  }

  Widget _botonesDeProcesos(Transfer transfer) {
    // Determinar el tipo de operación
    String tipoOperacion = transfer.descEstado == 'Por recibir' ? 'transferencia' : 'reclamo';

    // Si no es un estado válido, retornar un contenedor vacío
    if (transfer.descEstado != 'Por recibir' && transfer.descEstado != 'Por reclamar') {
      print('La operación no está en un estado válido para procesar.');
      return Container();
    }

    // Si el usuario actual es quien envió la operación, mostrar el botón de Anular
    if (transfer.idUserEnvia == _con.user.id) {
      print('El usuario logueado es quien envió la operación.');
      return MaterialButton(
        onPressed: () {
          _alertConfirm(
            "Confirmación",
            "¿Confirma anular esta $tipoOperacion?",
                () => _con.anularOperation(tipoOperacion),
            "Anular",
          );
        },
        color: Colors.red,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(50),
        ),
        child: const Center(
          child: Text(
            "Anular",
            style: TextStyle(color: Colors.white),
          ),
        ),
      );
    }

    // Si el usuario actual recibe la operación o es administrador
    if (transfer.idUserRecibe == _con.user.id ||
        (transfer.descEstado == 'Por reclamar' && _con.user.rol == 'Admin')) {
      print('El usuario logueado puede procesar la operación.');

      return Row(
        children: [
          Expanded(
            child: MaterialButton(
              onPressed: () {
                _alertConfirm(
                  "Confirmación",
                  "¿Confirma rechazar esta $tipoOperacion?",
                      () => _con.rejectOperation(transfer.id ?? '', tipoOperacion),
                  "Rechazar",
                );
              },
              color: Colors.red,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(50),
              ),
              child: const Center(
                child: Text(
                  "Rechazar",
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10), // Espacio entre los botones
          Expanded(
            child: MaterialButton(
              onPressed: () {
                _alertConfirm(
                  "Confirmación",
                  "¿Confirma aceptar esta $tipoOperacion?",
                      () => _con.acceptOperation(transfer.id ?? '', tipoOperacion),
                  "Aceptar",
                );
              },
              color: Colors.green.shade700,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(50),
              ),
              child: const Center(
                child: Text(
                  "Aceptar",
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ),
          ),
        ],
      );
    }

    // Si ninguna condición se cumple, retornar un contenedor vacío
    print('El usuario no es ni quien envía ni quien recibe la operación.');
    return Container();
  }


  Widget _buttonPorRecibir() {
    return MaterialButton(
      height: 35,
      onPressed: () {
        // Verificar si el estado de la transferencia es "Por Recibir"
        if (_con.transfer.descEstado == "Por Recibir") {
          // Acción para anular la transferencia
          //_con.anularTransferencia(); // Llama la función de anular
        } else {
          // Si no es "Por Recibir", no hacer nada o mostrar un mensaje
          print("La transferencia no puede ser anulada");
        }
      },
      color: _con.getColorForStatus(_con.transfer.descEstado ?? ''),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(7),
      ),
      child: Center(
        child: Text(
          _con.transfer.descEstado ?? '',
          style: TextStyle(
            color: Colors.white,
            fontSize: 12,
          ),
        ),
      ),
    );
  }



  /*
  Widget _buttonPorRecibir() {
    return MaterialButton(
      height: 35,
      onPressed: () {
        // Verificar si el estado de la transferencia es "Por Recibir"
        if (_con.transfer.descEstado == "Por Recibir") {
          // Acción para anular la transferencia
          //_con.anularTransferencia(); // Llama la función de anular
        } else {
          // Si no es "Por Recibir", no hacer nada o mostrar un mensaje
          print("La transferencia no puede ser anulada");
        }
      },
      color: _con.getColorForStatus(_con.transfer.descEstado ?? ''),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(7),
      ),
      child: Center(
        child: Text(
          _con.transfer.descEstado ?? '',
          style: TextStyle(
            color: Colors.white,
            fontSize: 12,
          ),
        ),
      ),
    );
  }


   */




  // Método para construir la lista de pallets
  Widget _listPalets(List<Pallet> pallets) {
    return ListView.builder(
      shrinkWrap: true, // Para evitar conflictos de tamaño dentro de una columna
      physics: NeverScrollableScrollPhysics(), // Para evitar que el ListView tenga scroll independiente
      itemCount: pallets.length,
      itemBuilder: (context, index) {
        return Container(
          padding: EdgeInsets.all(2),
          margin: EdgeInsets.all(2),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.grey),
            boxShadow: [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 5.0,
                spreadRadius: 2.0,
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              Image.asset('assets/img/pallet.png', width: 20, height:20),
              Text(pallets[index].descripcion ?? ''),
              Icon(Icons.check, color: Colors.green,),
            ],
          )
        );
      },
    );
  }

  Widget _backAndTitle() {
    return SafeArea(
      child: Container(
        //margin: EdgeInsets.all(12),
        child: Row(
          children: [
            IconButton(
              onPressed: _con.close,
              icon: Icon(
                Icons.arrow_back_ios,
                color: Colors.white,
                size: 25,
              ),
            ),
            Text('Editar Transferencia', style: TextStyle( fontSize: 20, color: Colors.white),)
          ],
        ),
      )
    );
  }

  Widget _buildTextInfTransf(String title, String? description) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6 ),
      child: RichText(
        text: TextSpan(
          children: [
            TextSpan(
              text: title,
              style: TextStyle(
                color: MyColors.secondyColor,
                fontWeight: FontWeight.w600,
                fontSize: 15,
              ),
            ),
            TextSpan(
              text: description ?? '',
              style: TextStyle(
                fontWeight: FontWeight.w500,
                fontSize: 14,
                //color: MyColors.secondyColor,
                color: Color(0xff78828a),
              ),
            ),

          ],
        ),
      ),
    );
  }

  Widget _buildDateText(String title, DateTime? date) {
    if (date == null) {
      return SizedBox.shrink();
    }
    String formattedDate = _formatDate(date);
    if (formattedDate == "N/A") {
      return Container();
    }
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: RichText(
        text: TextSpan(
          children: [
            TextSpan(
              text: title,
              style: TextStyle(
                color: MyColors.secondyColor,
                fontWeight: FontWeight.w600,
                fontSize: 15,
              ),
            ),
            TextSpan(
                text: formattedDate,
                style: TextStyle(
                  fontWeight: FontWeight.w500,
                  fontSize: 14,
                  //color: MyColors.secondyColor,
                  color: Color(0xff78828a),
                )
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    if (date == DateTime(1, 1, 1)) {
      return "N/A";
    }
    return DateFormat('dd \'de\' MMMM yyyy,  h:mm a').format(date);
    //return DateFormat('d \'de\' MMMM yyyy, h:mm a', 'es_ES').format(date);
  }

  Widget _standartPallet() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 10),
      padding: EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Image.asset(
            'assets/img/pallet.png',
            height: 17,
          ),
          SizedBox(width: 7),
          Text(
            'Transferencia Estándar',
            style: TextStyle(
                fontSize: 12,
                color: Colors.green
            ),
          )
        ],
      ),
    );
  }

  Widget _textFieldObservaciones() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 0, vertical: 0),
      padding: EdgeInsets.all(10),
      child: TextField(
        controller: _con.observacionesController, // Controlador para capturar el texto
        maxLines: 5,
        maxLength: 255,
        decoration: InputDecoration(
          filled: false,
          hintText: _con.transfer.observaciones ?? '',
          hintStyle: TextStyle(fontSize: 14, color: Colors.black),
          border: InputBorder.none,
          contentPadding: EdgeInsets.all(10),
          suffixIcon: Icon(
            Icons.description,
            color: MyColors.primarycolor,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(5),
            borderSide: BorderSide(color: MyColors.secondyColor),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(5),
            borderSide: BorderSide(color: MyColors.secondyColor),
          ),
        ),
      ),
    );
  }


  void refresh() {
    setState(() {

    });
  }
}
