
import 'package:bonilla_portal/src/pages/client/transfers/create/reclame/reclame_create_controlles.dart';
import 'package:bonilla_portal/src/widgets/no_data_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:bonilla_portal/src/utils/my_colors.dart';
import 'package:provider/provider.dart';

import '../../../../../models/pallet.dart';
import '../../../../../utils/my_snackbar.dart';
import '../../../../../utils/utils.dart';
import '../../../../../widgets/loading_text_widget.dart';


class ReclameCreatePage extends StatefulWidget {
  const ReclameCreatePage({Key key}) : super(key: key);

  @override
  State<ReclameCreatePage> createState() => _ReclameCreateState();
}

class _ReclameCreateState extends State<ReclameCreatePage> {
  ScrollController _scrollController = ScrollController(); // ScrollController para paginación

  String searchQuery = '';
  bool isSearchExpanded = false; // Controla si el buscador está expandido
  FocusNode _focusNode; // FocusNode para controlar el enfoque del TextField

  @override
  void initState() {
    super.initState();
    _focusNode = FocusNode(); // Inicializamos el FocusNode

    // Inicializa el controlador de pallets después de que el contexto esté listo
    SchedulerBinding.instance.addPostFrameCallback((timeStamp) {
      final controller = Provider.of<ReclameCreateController>(context, listen: false);
      controller.init(context, refresh);
    });

    // Añadir el listener al scrollController para detectar el final del scroll
    _scrollController.addListener(() {
      if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200) {
        final controller = Provider.of<ReclameCreateController>(context, listen: false);
        if (!controller.isLoading) {
          controller.loadPallets();
        }
      }
    });
  }




  @override
  Widget build(BuildContext context) {
    final controller = Provider.of<ReclameCreateController>(context);
    return Scaffold(
      appBar: AppBar(
        title: Text('Crear Reclamo'),
      ),
      body: controller.isLoading && controller.pallet.isEmpty
          ? Center(child: CircularProgressIndicator()) // Indicador de carga inicial
          : GestureDetector(
        behavior: HitTestBehavior.opaque, // Detectar toques en cualquier parte de la pantalla
        onTap: () {
          if (controller.isSearchExpanded) {
            controller.clearSearch(); // Contraer el buscador al hacer clic fuera
          }
        },
        child: Stack(
          children: [
            CustomScrollView(
              controller: _scrollController, // Usamos el ScrollController para la paginación
              slivers: [
                // Sliver para el buscador y los widgets fijos al inicio
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 15),
                    child: Column(
                      children: [
                        _searchBar(), // Mostrar el buscador al ingresar
                        _textCualquiera("Pallets a Reclamar", 16), // Título o texto
                        _selectedPaletDisplay(), // Mostrar el usuario seleccionado si existe
                        const SizedBox(height: 20,),
                      ],
                    ),
                  ),
                ),

              ],
            ),
            if (controller.isSearchExpanded) _paletListOverlay(), // Mostrar la lista encima de la pantalla principal
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: EdgeInsets.all(15),
        height: MediaQuery.of(context).size.height * 0.1,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _buttonCancel(),
            _buttonReclamer(),
          ],
        ),
      ),
    );
  }


  Widget _searchBar() {
    //final connectivityService = Provider.of<ConnectivityService>(context);
    return Consumer<ReclameCreateController>(
        builder: (context, controller, child) {
          return Container(
            width: MediaQuery.of(context).size.width,
            margin: EdgeInsets.symmetric(vertical: 20),
            child: GestureDetector(
              onTap: () {

                controller.alternarBusquedExpandida(refresh); // Expandir el buscador
                Future.delayed(Duration(milliseconds: 200), () {
                  FocusScope.of(context).requestFocus(controller.focusNode); // Enfocar el buscador y mostrar el teclado
                });
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                height: controller.isSearchExpanded ? 80 : 50, // Expandir el contenedor si se hace clic
                child: TextField(
                  onChanged: controller.onChangeText, // Llama al controlador cuando cambia el texto
                  focusNode: controller.focusNode, // Asignar el FocusNode desde el controlador
                  enabled: controller.isSearchExpanded, // Habilitar solo si está expandido
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: controller.searchTerm.isNotEmpty
                        ? IconButton(
                      icon: const Icon(Icons.clear),
                      color: MyColors.primarycolor,
                      onPressed: () {
                        controller.clearSearch(); // Limpiar búsqueda y recargar la lista
                      },
                    )
                    : null,
                    labelText: 'Buscar Palets',
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.all(5),
                  ),

                ),
              ),
            ),
          );
        }
    );
  }

  Widget _paletListOverlay() {
    final controller = Provider.of<ReclameCreateController>(context);
    List<Pallet> filteredPalets = controller.getFilteredPalets();
    bool isLoading = controller.isLoading;
    String errorMessage = controller.errorMessage;

    return Positioned(
      top: 100,
      left: 10,
      right: 10,
      child: Container(
        height: MediaQuery.of(context).size.height * 0.35,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.grey),
          boxShadow: const [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 5.0,
              spreadRadius: 2.0,
            ),
          ],
        ),
        child: isLoading && filteredPalets.isEmpty
            ? Center(child: LoadingTextWidget(text: "Cargando palets...", fontSize: 18))
            : errorMessage != null
            ? Center(child: NoDataWidget(text: errorMessage))
            : filteredPalets.isEmpty
            ? Center(
          child: Text(
            "No se encontraron pallets.",
            style: TextStyle(fontSize: 16, color: Colors.grey),
          ),
        )
            : ListView.builder(
          itemCount: filteredPalets.length,
          itemBuilder: (context, index) {
            Pallet pallet = filteredPalets[index];
            return ListTile(
              title: Text(
                pallet.descripcion ?? '',
                style: TextStyle(color: MyColors.secondyColor),
              ),
              onTap: () {
                controller.selectPalet(pallet.id, pallet.descripcion, refresh);
              },
            );
          },
        ),
      ),
    );
  }

  Widget _selectedPaletDisplay() {
    final controller = Provider.of<ReclameCreateController>(context);
    List<Pallet> selectedPalets = controller.selectedPalets;

    return selectedPalets.isNotEmpty
        ? Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        //_textCualquiera("Palets seleccionados para reclamar:", 16),
        const SizedBox(height: 10),
        ListView.builder(
          shrinkWrap: true,
          physics: NeverScrollableScrollPhysics(),
          itemCount: selectedPalets.length,
          itemBuilder: (context, index) {
            Pallet pallet = selectedPalets[index];
            return Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Image.asset('assets/img/pallet.png', width: 25, height: 25),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Text(
                        pallet.descripcion ?? '',
                        style: TextStyle(color: MyColors.secondyColor, fontSize: 15),
                      ),
                    ),
                    Spacer(),
                    IconButton(
                      icon: Icon(Icons.delete, color: Colors.red),
                      onPressed: () {
                        controller.removeSelectedPalet(pallet.id); // Eliminar de la lista
                      },
                    ),
                  ],
                ),
                Divider(height: 1),
              ],
            );
          },
        ),
      ],
    )
        : Container();
  }

  Widget _textCualquiera(String textApp, double fontSize) {
    return Container(
      //color: Colors.red,
      //width: double.infinity,
      //margin: EdgeInsets.symmetric(horizontal: 25, vertical: 15),
      padding: EdgeInsets.symmetric(vertical: 10),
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
              //color: Color(0xff78828a)
            ),
          ),
        ],
      ),

    );
  }

  Widget _buttonCancel() {
    return Container(
      width: MediaQuery.of(context).size.width * 0.42,
      child: MaterialButton(
        height: 50,
        onPressed: (){
          //FirebaseMessaging.instance.getToken().then((token) {
          //  print("Token de dispositivo: $token");
          //});

          Navigator.pop(context);
        },
        color: MyColors.primarycolor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(50),
        ),
        child: Center(
          child: Text("Cancelar", style: TextStyle(color: Colors.white),),
        ),
      ),
    );
  }

  Widget _alertConfirm( String title, String content, Function onPress, String textButton) {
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

  Widget _buttonReclamer() {
    return Consumer<ReclameCreateController>(
      builder: (context, controller, child) {
        return Container(
          width: MediaQuery.of(context).size.width * 0.42,
          child: MaterialButton(
            height: 50,
            onPressed: () async {
              if (controller.selectedPalets.isEmpty) {
                MySnackbar.show(context, "Para generar el reclamo, seleccione al menos un pallet");
                return;
              }
              // Imprimir los pallets seleccionados
              print("Palets seleccionados para enviar:");
              for (var pallet in controller.selectedPalets) {
                print("ID: ${pallet.id}, Descripción: ${pallet.descripcion}");
              }
              _alertConfirm("Confirmación", "¿Confirmar reclamo?", controller.enviarReclamo, "Si");
            },
            color: MyColors.secondyColor,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(50),
            ),
            child: Text("Reclamar", style: TextStyle(color: Colors.white)),
          ),
        );
      },
    );
  }


  @override
  void dispose() {
    _scrollController.dispose(); // Liberamos el ScrollController
    _focusNode.dispose(); // Liberamos el FocusNode cuando no se usa
    super.dispose();
  }


  void refresh() {
    setState(() {}); // CTRL + S
  }

}
