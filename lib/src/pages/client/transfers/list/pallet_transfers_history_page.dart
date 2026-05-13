import 'package:bonilla_portal/src/pages/client/transfers/list/transfers_history_controller.dart';
import 'package:bonilla_portal/src/widgets/loading_text_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:bonilla_portal/src/utils/my_colors.dart';
import 'package:bonilla_portal/src/widgets/no_data_widget.dart';
import 'package:intl/intl.dart';
import 'package:bonilla_portal/src/models/transfer.dart';

import '../../../../models/pallet.dart';
import '../../../../utils/utils.dart';

class PalletTransfersHistoryPage extends StatefulWidget {
  final Pallet? pallet;

  const PalletTransfersHistoryPage({Key? key, this.pallet}) : super(key: key);

  @override
  _PalletTransfersHistoryPageState createState() => _PalletTransfersHistoryPageState();
}

class _PalletTransfersHistoryPageState extends State<PalletTransfersHistoryPage> {

  TransfersHistoryController _con = new TransfersHistoryController();

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    SchedulerBinding.instance.addPostFrameCallback((timeStamp) {
      _con = TransfersHistoryController();
      _con.init(context, refresh);
      if (widget.pallet != null) {
        _con.setPalletId(widget.pallet!); // Establece el ID del pallet
      }
      _fetchTransferHistory();
    });
  }

  Future<List<Transfer>> _fetchTransferHistory() async {
    return await _con.getHistoryByPallet();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Histórico de transferencias'),
      ),
      body: Column(
        children: [
          _textTitle('Pallet:   ', _con.pallet?.descripcion ?? ''),
          Expanded(
            child: FutureBuilder<List<Transfer>>(
              future: _fetchTransferHistory(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(
                    child: LoadingTextWidget(
                      text: "Cargando Historial del Pallet..",
                      fontSize: 18,
                    ),
                  );
                } else if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                } else {
                  final list = snapshot.data;
                  if (list == null || list.isEmpty) {
                    return Center(child: NoDataWidget(text: 'No tienes historial de transferencias'));
                  }
                  return ListView.builder(
                    padding: EdgeInsets.symmetric(horizontal: 10, vertical: 0),
                    itemCount: list.length,
                    itemBuilder: (context, index) {
                      final transfer = list[index];
                      return _buildTransferItem(transfer);
                    },
                  );
                }
              },
            ),
          ),
        ],
      ),
    );
  }


  Widget _buildTransferItem(Transfer transfer) {
    return Column(
      children: [
        Container(
          width: MediaQuery.of(context).size.width * 1,
          margin: EdgeInsets.symmetric(vertical: 15),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            boxShadow: [BoxShadow(
              color: Colors.black12,
              blurRadius: 20,
              offset: Offset(0, 10),
            )],
          ),
          child: GestureDetector(
            onTap: (){
              //_con.openBottomSheet(transfer);
              },
            child: Column(
              children: [
                Row( mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      height: 100,
                      //margin: EdgeInsets.only(top: 10),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: FadeInImage(
                          image: (transfer.fotoFile != null && transfer.fotoFile!.isNotEmpty)
                              ? NetworkImage(transfer.fotoFile!)
                              : AssetImage('assets/img/no-image.png') as ImageProvider,
                          fit: BoxFit.contain,
                          fadeInDuration: Duration(milliseconds: 50),
                          placeholder: AssetImage('assets/img/no-image.png'),
                          //placeholder: AssetImage('assets/img/pallet.png'),
                        ),
                      ),
                    ),
                    //Image.asset('assets/img/pallet.png', width: 30, height:30),
                    Container(
                      width: MediaQuery.of(context).size.width * 0.56,
                      //color: Colors.orange,
                      padding: EdgeInsets.all(7),//color: Colors.green,
                      child: Column( mainAxisAlignment: MainAxisAlignment.spaceAround,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildTextInfTransf('ID: ', transfer.codigoInterno ?? ''),
                          Row( children: [
                            _buildTextInfTransf('Estado:     ', ''),
                            Center(child: Container(
                                padding: EdgeInsets.all(6),
                                decoration: BoxDecoration( borderRadius:  BorderRadius.circular(5), color: _con.getColorForStatus(transfer.descEstado ?? '')),
                                child: Text(transfer.descEstado ?? '', style: TextStyle(color: Colors.white, fontSize: 12,),))
                            ),
                          ],
                          )
                        ], ),
                    )
                  ],
                ),
                Container(
                  padding: EdgeInsets.symmetric(vertical: 8, horizontal: 10),
                  //color: Colors.green,
                  child: Column( crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildTextInfTransf('Envia Usuario: ', transfer.nombreUserEnvia ?? ''),
                      _buildDateText('Fecha Envío: ', transfer.fechaEnvio),
                      _buildTextInfTransf('Recibe Usuario: ', transfer.nombreUserRecibe),
                      _buildDateText('Fecha Recibido: ', transfer.fechaRecibo),
                      _buildDateText('Fecha Rechazado: ', transfer.fechaRechazo),
                      _buildDateText('Fecha Anulado: ', transfer.fechaAnulado),
                    ],),
                ),
                /*
                  ListTile(
                    leading: Image.asset('assets/img/pallet.png', width: 30, height:30),
                    title: Text(transfer.id),
                    trailing: Container(
                        height: MediaQuery.of(context).size.height * 0.045,
                        width: MediaQuery.of(context).size.width * 0.30,
                        decoration: BoxDecoration( borderRadius:  BorderRadius.circular(5), color: _con.getColorForStatus(transfer.descEstado)),
                        child: Center(child: Text(transfer.estado, style: TextStyle(color: Colors.white, fontSize: 12,),))),
                    //subtitle: Text(pallet.descEstado),
                    onTap: () {
                      // Acción al seleccionar un palet
                      print('Pallet seleccionado: ${transfer.id}');
                    },
                  ),

                   */
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTextInfTransf(String title, String? description) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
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
      return Container();
    }
    String formattedDate = _formatDate(date);
    if (formattedDate == "N/A") {
      return Container();
    }
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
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


  Widget _textTitle(String title, String description) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(vertical: 20, horizontal: 15),
      child: RichText(
        text: TextSpan(
          children: [
            TextSpan(
              text: title,
              style: TextStyle(
                color: MyColors.secondyColor,
                fontWeight: FontWeight.w700,
                fontSize: 19,
              ),
            ),
            TextSpan(
              text: description,
              style: TextStyle(
                fontWeight: FontWeight.w500,
                fontSize: 19,
                //color: MyColors.secondyColor,
                color: Color(0xff78828a),
              ),
            ),
          ],
        ),
      ),
    );
  }


  Widget _textFieldSearch() {
    return Container(
      //color: Colors.purple,
      width: MediaQuery.of(context).size.width * 1,
      padding: EdgeInsets.symmetric(vertical: 20, horizontal: 10),
      child: TextField(
        onChanged: _con.onChangeText,
        decoration: InputDecoration(
            filled: false,
            fillColor: Colors.white,
            //fillColor: Color(0xfff6f8fe),
            prefixIcon: Icon(Icons.search_sharp,size: 25, color: MyColors.secondyColor ,),
            hintText: 'Buscar.. ',
            hintStyle: TextStyle(fontSize: 13, color: Colors.grey[500] ),
            enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(5),
                borderSide: BorderSide(color: MyColors.secondyColor)),
            focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(5),
                borderSide: BorderSide(color:MyColors.secondyColor)),
            //borderSide: BorderSide(color: Colors.grey[300])),
            contentPadding:  EdgeInsets.all(1)),
      ),
    );
  }


  void refresh() {
    setState(() {}); // CTRL + S
  }

}
