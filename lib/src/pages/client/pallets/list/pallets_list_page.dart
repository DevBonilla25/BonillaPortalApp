
import 'package:bonilla_portal/src/pages/client/pallets/list/pallets_list_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:bonilla_portal/src/models/pallet.dart';
import 'package:bonilla_portal/src/utils/my_colors.dart';
import 'package:bonilla_portal/src/utils/utils.dart';
import 'package:provider/provider.dart';

import '../../../../widgets/loading_text_widget.dart';
import '../../transfers/list/pallet_transfers_history_page.dart';

class PalletsListPage extends StatefulWidget {
  const PalletsListPage({Key? key}) : super(key: key);

  @override
  _PalletsListPageState createState() => _PalletsListPageState();
}

class _PalletsListPageState extends State<PalletsListPage> {
  ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();

    // Inicializa el controlador de pallets después de que el contexto esté listo
    SchedulerBinding.instance.addPostFrameCallback((_) {
      final controller = Provider.of<PalletsListController>(context, listen: false);
      controller.init(context, refresh);
    });

    // Añadir el listener al scrollController para detectar el final del scroll
    _scrollController.addListener(() {
      if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200) {
        final controller = Provider.of<PalletsListController>(context, listen: false);
        if (!controller.isLoading) {
          controller.loadPallets();
        }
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
    final controller = Provider.of<PalletsListController>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pallets'),
        actions: [_addTransfers(),_addReclamo()],
      ),
      body: controller.isLoading && controller.pallet.isEmpty
          ? Center(child: LoadingTextWidget(text: "Cargando tus palets...", fontSize: 18,)) // Indicador de carga inicial
          : CustomScrollView(
        controller: _scrollController,
        slivers: [
          // Campo de búsqueda
          SliverToBoxAdapter(
            child: _textFieldSearchPallet(),
          ),

          // Título "Mis Pallets"
          SliverToBoxAdapter(
            child: _textCualquiera("Mis Pallets", 18),
          ),

          // Espacio opcional
          SliverToBoxAdapter(
            child: SizedBox(height: 10),
          ),

          // Lista de pallets con paginación
          SliverList(
            delegate: SliverChildBuilderDelegate(
                  (context, index) {
                if (index < controller.pallet.length) {
                  final pallet = controller.pallet[index];
                  return _buildPalletItem(pallet);
                } else if (controller.hasMoreData) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    child: Center(
                      child: LoadingTextWidget(text: "Cargando tus palets...", fontSize: 18),
                    ),
                  );
                } else {
                  return null; // No muestra el indicador si no hay más datos
                }
              },
              childCount: controller.pallet.length < 10 || !controller.hasMoreData
                  ? controller.pallet.length
                  : controller.pallet.length + 1,
            ),
          ),
        ],
      ),
    );
  }


  Widget _buildPalletItem(Pallet pallet) {
    return Column(
      children: [
        Container(
          width: MediaQuery.of(context).size.width * 1,
          margin: EdgeInsets.symmetric(vertical: 5, horizontal: 10),
          padding: EdgeInsets.all(2),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                  color: Colors.black12, //New
                  blurRadius: 8.0,
                  offset: Offset(0, 0,))
            ],
          ),
          child: ListTile(
            leading: Image.asset('assets/img/pallet.png', width: 30, height:30),
            title: Text(pallet.descripcion ?? ''),
            trailing: Consumer<PalletsListController>(
              builder: (context, controller, child) {
                return Container(
                    height: MediaQuery.of(context).size.height * 0.05,
                    width: MediaQuery.of(context).size.width * 0.30,
                    decoration: BoxDecoration( borderRadius:  BorderRadius.circular(5), color: controller.getColorForStatus(pallet.descEstado ?? '')),
                    child: Center(child: Text(pallet.descEstado ?? '', style: TextStyle(color: Colors.white, fontSize: 12,),)));
              }
            ),
            //subtitle: Text(pallet.descEstado),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => PalletTransfersHistoryPage(pallet: pallet),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _textFieldSearchPallet() {
    return Container(
      margin: EdgeInsets.symmetric(vertical: 20, horizontal: 10),
      width: MediaQuery.of(context).size.width * 1,
      child: Consumer<PalletsListController>(
        builder: (context, controller, child) {
          return TextField(
            onChanged: controller.onChangeText, // Llama al controlador cuando cambia el texto
            decoration: InputDecoration(
              prefixIcon: Icon(
                Icons.search_sharp,
                size: 25,
                color: MyColors.secondyColor,
              ),
              suffixIcon: controller.searchTerm.isNotEmpty
                  ? IconButton(
                icon: Icon(Icons.clear),
                color: MyColors.primarycolor,
                onPressed: () {
                  controller.clearSearch(); // Limpiar búsqueda y recargar la lista
                },
              )
                  : null,
              hintText: 'Buscar pallets.. ',
              hintStyle: TextStyle(fontSize: 13, color: Colors.grey[500]),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(25),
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

  // Este es unicamente un diseño del buscador
  Widget onChangeTextPallet() {
    return Container(
      //color: Colors.purple,
      width: MediaQuery.of(context).size.width * 1,
      padding: EdgeInsets.symmetric(vertical: 20, horizontal: 10),
      child: TextField(
        //onChanged: _con.onChangeText,
        decoration: InputDecoration(
            filled: false,
            fillColor: Colors.white,
            //fillColor: Color(0xfff6f8fe),
            prefixIcon: Icon(Icons.search_sharp,size: 25, color: MyColors.secondyColor ,),
            hintText: 'Buscar pallets',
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

  Widget _addTransfers() {
    return Consumer<PalletsListController>(
        builder: (context, controller, child) {
          return Row(
            children: [
              IconButton(onPressed:
              controller.goToTransfersCreatePage,
                icon: Icon(Icons.swap_horiz),iconSize: 34,tooltip: 'Transferir palet'),
               ],
          );
        }
    );
  }

  Widget _addReclamo() {
    return Consumer<PalletsListController>(
        builder: (context, controller, child) {
          if(controller.user?.rol != 'Cliente') {
            return Row(
              children: [
                IconButton(onPressed:
                controller.goToReclameCreatePage,
                  icon: Icon(Icons.note_add),iconSize: 24, tooltip: 'Reclamar palet',),
              ],
            );
          }
          return Container();

        }
    );
  }

  Widget _textCualquiera(String textApp, double fontSize) {
    return Container(
      //color: Colors.red,
      width: double.infinity,
      //margin: EdgeInsets.symmetric(horizontal: 25, vertical: 15),
      padding: EdgeInsets.symmetric(vertical: 10, horizontal: 15),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            textApp,
            textAlign: TextAlign.center,
            style: SafeGoogleFont (
                'Plus Jakarta Sans',
                fontSize: fontSize,
                fontWeight: FontWeight.w700,
                //height: 1.4444444444
                letterSpacing: 0.09,
                color: MyColors.primarycolor
                //color: MyColors.secondyColorOpacity,
            ),
          ),
        ],
      ),

    );
  }

  void refresh() {
    setState(() {
      // CTRL+ S
    });
  }
}
