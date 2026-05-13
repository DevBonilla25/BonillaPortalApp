import 'package:bonilla_portal/src/pages/client/transfers/detail/transfers_detail_page.dart';
import 'package:bonilla_portal/src/pages/client/transfers/list/transfers_history_controller.dart';
import 'package:bonilla_portal/src/widgets/loading_text_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:bonilla_portal/src/utils/my_colors.dart';
import 'package:intl/intl.dart';
import 'package:bonilla_portal/src/models/transfer.dart';
import 'package:provider/provider.dart';


class UserTransfersHistoryPage extends StatefulWidget {
  const UserTransfersHistoryPage({Key? key}) : super(key: key);

  @override
  _UserTransfersHistoryPageState createState() => _UserTransfersHistoryPageState();
}

class _UserTransfersHistoryPageState extends State<UserTransfersHistoryPage> {
  ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();

    // Inicializa el controlador de transferencias después de que el contexto esté listo
    SchedulerBinding.instance.addPostFrameCallback((_) {
      final controller = Provider.of<TransfersHistoryController>(context, listen: false);
      controller.init(context, refresh);
    });

    // Añadir el listener al scrollController
    _scrollController.addListener(() {
      if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200) {
        // Cargar más transferencias
        final controller = Provider.of<TransfersHistoryController>(context, listen: false);
        controller.loadTransfers();
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = Provider.of<TransfersHistoryController>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tus Transferencias'),
      ),
      body: controller.isLoading && controller.transfers.isEmpty
          ? Center(child: LoadingTextWidget(text: "Cargando tus transferencias...", fontSize: 18,))
          : RefreshIndicator(
              onRefresh: () async {
                // Llama a la función de refrescar transferencias en el controlador
                await controller.refreshTransfers();
              },
                child: CustomScrollView(
        controller: _scrollController,
        slivers: [
            SliverToBoxAdapter(
              child: _textFieldSearch(), // Widget de búsqueda
            ),
            const SliverToBoxAdapter(
              child: SizedBox(height: 0), // Espacio opcional
            ),
            SliverList(
              delegate: SliverChildBuilderDelegate(
                    (context, index) {
                  if (index < controller.transfers.length) {
                    final transfer = controller.transfers[index];
                    return _buildTransferItem(transfer);
                  } else {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      child: Center(child: LoadingTextWidget(text: "Cargando tus transferencias...", fontSize: 18,),),
                    );
                  }
                },
                childCount: controller.hasMoreData ? controller.transfers.length + 1 : controller.transfers.length,
              ),
            ),
        ],
      ),
          ),
    );
  }

  Widget _buildTransferItem(Transfer transfer) {
    /*
    //Estas lineas comentadas sirven para obtener y mostrar la imagen que se sube al servidor de ASP.NET DE MANERA LOCAL
    // Construir la URL de la imagen
    String baseUrl = Environment.apiBonillaPortal; // Asegúrate de que esto esté correctamente definido
    String folder = '/thumbnails/';
    String fotoUrl;
    if (transfer.foto != null  && transfer.foto.isNotEmpty) {
      fotoUrl = baseUrl + folder + transfer.foto; // Concatenar la URL
    }
     */

    return Column(
      children: [
        Container(
          width: MediaQuery.of(context).size.width * 1,
          margin: const EdgeInsets.symmetric(vertical: 15, horizontal: 10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            boxShadow: const [BoxShadow(
              color: Colors.black12,
              blurRadius: 20,
              offset: Offset(0, 10),
            )],
          ),
          child: GestureDetector(
            onTap: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => TransfersDetailPage(transfer: transfer),
                ),
              );
              // Si result es true, se actualiza la lista de transferencias
              if (result == true) {
                final controller = Provider.of<TransfersHistoryController>(context, listen: false);
                await controller.refreshTransfers();  // Actualizar las transferencias
              }
            },
            child: Column(
              children: [
                Row(
                //MANTENGO A CADA UNO APEGADO A LOS BORDES HORIZONTALES EXTREMOS
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      height: 100, width: 150,
                      //margin: EdgeInsets.only(top: 10),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(5),
                        child: FadeInImage(
                          image: (transfer.foto != null && transfer.foto!.isNotEmpty)
                              ? NetworkImage(transfer.foto!)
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
                    //Image.asset('assets/img/pallet.png', width: 30, height:30),
                    Container(
                      width: MediaQuery.of(context).size.width * 0.52,
                      //color: Colors.red,
                      padding: EdgeInsets.all(10), //color: Colors.green,
                      child: Column( mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          _buildTextInfTransf('ID: ', transfer.codigoInterno ?? ''),
                          Row( children: [
                            _buildTextInfTransf('Estado:     ', ''),
                            // En lugar de usar _con, obtén el controlador del Provider.
                            Center(
                              child: Consumer<TransfersHistoryController>(
                                builder: (context, controller, child) {
                                  return Container(
                                    padding: EdgeInsets.all(6),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(5),
                                      color: controller.getColorForStatus(transfer.descEstado ?? ''),
                                    ),
                                    child: Text(
                                      transfer.descEstado ?? '',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 12,
                                      ),
                                    ),
                                  );
                                },
                              ),
                            )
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
                style: const TextStyle(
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

  Widget _textFieldSearch() {
    return Container(
      width: MediaQuery.of(context).size.width,
      padding: EdgeInsets.symmetric(vertical: 20, horizontal: 10),
      child: Consumer<TransfersHistoryController>(
        builder: (context, controller, child) {
          return TextField(
            onChanged: controller.onChangeText, // Llama a la función del controlador
            decoration: InputDecoration(
              filled: false,
              fillColor: Colors.white,
              prefixIcon: Icon(Icons.search_sharp, size: 25, color: MyColors.secondyColor),
              hintText: 'Buscar.. ',
              hintStyle: TextStyle(fontSize: 13, color: Colors.grey[500]),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(5),
                borderSide: BorderSide(color: MyColors.secondyColor),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(5),
                borderSide: BorderSide(color: MyColors.secondyColor),
              ),
              contentPadding: EdgeInsets.all(1),
            ),
          );
        },
      ),
    );
  }

  void refresh() {
    setState(() {}); // CTRL + S
  }

}
