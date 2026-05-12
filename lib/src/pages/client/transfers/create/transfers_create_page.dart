
import 'package:bonilla_portal/src/pages/client/transfers/create/transfers_create_controller.dart';
import 'package:bonilla_portal/src/widgets/no_data_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:bonilla_portal/src/utils/my_colors.dart';
import 'package:provider/provider.dart';

import '../../../../models/pallet.dart';
import '../../../../models/user.dart';
import '../../../../utils/my_snackbar.dart';
import '../../../../utils/utils.dart';
import '../../../../widgets/loading_text_widget.dart';
import 'package:dotted_border/dotted_border.dart';


class TransfersCreatePage extends StatefulWidget {
  const TransfersCreatePage({Key key}) : super(key: key);

  @override
  State<TransfersCreatePage> createState() => _TransfersCreateState();
}

class _TransfersCreateState extends State<TransfersCreatePage> {
  //final TransfersCreateController controller = TransfersCreateController();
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
      final controller = Provider.of<TransfersCreateController>(context, listen: false);
      controller.init(context, refresh);
    });

    // Añadir el listener al scrollController para detectar el final del scroll
    _scrollController.addListener(() {
      if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200) {
        final controller = Provider.of<TransfersCreateController>(context, listen: false);
        if (!controller.isLoading) {
          controller.loadPalletsById();
        }
      }
    });
  }




  @override
  Widget build(BuildContext context) {
    final controller = Provider.of<TransfersCreateController>(context);
    return Scaffold(
      appBar: AppBar(
        title: Text('Nueva Transferencia'),
      ),
      body: controller.isLoading && controller.pallet.isEmpty
          ? Center(child: CircularProgressIndicator()) // Indicador de carga inicial
          : GestureDetector(
        behavior: HitTestBehavior.opaque, // Detectar toques en cualquier parte de la pantalla
        onTap: () {
          if (controller.isSearchExpanded) {
            controller.cerrarBuscador(refresh); // Contraer el buscador al hacer clic fuera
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
                        if (controller.selectedUserId != null) _selectedUserDisplay(), // Mostrar el usuario seleccionado si existe
                        const SizedBox(height: 20,),
                        addPaletPhoto(),
                        const SizedBox(height: 20),
                        _textCualquiera("Selecciona Pallets a Transferir", 16), // Título o texto
                      ],
                    ),
                  ),
                ),

                // SliverList para mostrar la lista de pallets (convertimos la lista en slivers)
                SliverList(
                  delegate: SliverChildBuilderDelegate(
                        (context, index) {
                      if (index < controller.pallet.length) {
                        var pallet = controller.pallet[index];
                        return _checkboxSelectorPallets(pallet, index); // Elementos de la lista de pallets
                      } else if (controller.isLoading) {
                        return Center(child: CircularProgressIndicator()); // Mostrar indicador de carga
                      } else {
                        return SizedBox.shrink(); // Si no hay más datos, no mostrar nada
                      }
                    },
                    childCount: controller.pallet.length + (controller.isLoading ? 1 : 0), // Mostrar un elemento extra si estamos cargando más
                  ),
                ),
              ],
            ),

            if (controller.isSearchExpanded) _userListOverlay(), // Mostrar la lista encima de la pantalla principal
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
            _buttonTransfer(),
          ],
        ),
      ),
    );
  }


  Widget _searchBar() {
    //final connectivityService = Provider.of<ConnectivityService>(context);
    return Consumer<TransfersCreateController>(
      builder: (context, controller, child) {
        return Container(
          width: MediaQuery.of(context).size.width,
          padding: EdgeInsets.symmetric(vertical: 10),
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
                focusNode: controller.focusNode, // Asignar el FocusNode desde el controlador
                enabled: controller.isSearchExpanded, // Habilitar solo si está expandido
                decoration: const InputDecoration(
                  labelText: 'Selecciona un Usuario',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.search),
                  contentPadding: EdgeInsets.all(5),
                ),
                onChanged: (query) {
                  controller.actualizarConsultaBusqueda(query, refresh); // Actualizar la consulta de búsqueda
                },
              ),
            ),
          ),
        );
      }
    );
  }

  Widget _userListOverlay() {
    final controller = Provider.of<TransfersCreateController>(context);
    List<User> filteredUsers = controller.getFilteredUsers();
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
        child: isLoading
            ? Center(
          child: LoadingTextWidget(text: "Cargando usuarios...", fontSize: 18),
        )
            : errorMessage != null
            ? Center(
          child:  NoDataWidget(text: errorMessage,)
        )
            : filteredUsers.isEmpty
            ? Center(
          child: Text(
            "No se encontraron usuarios.",
            style: TextStyle(fontSize: 16, color: Colors.grey),
          ),
        )
            : ListView.builder(
          shrinkWrap: true,
          itemCount: filteredUsers.length,
          itemBuilder: (context, index) {
            User user = filteredUsers[index];
            return ListTile(
              title: Text(
                '${user.nombres} ${user.apellidos}',
                style: TextStyle(color: MyColors.secondyColor),
              ),
              subtitle: Text('${user.razonSocial} - ${user.rol}'),
              onTap: () {
                controller.selectUser(user.id, user.nombres, user.apellidos, user.firebaseToken, refresh);
              },
            );
          },
        ),
      ),
    );
  }


  Widget _selectedUserDisplay() {
    final controller = Provider.of<TransfersCreateController>(context);
    User selectedUser = controller.users.firstWhere((user) => user.id == controller.selectedUserId, orElse: () => null);
    return selectedUser != null
        ? Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _textCualquiera("Usuario a enviar:", 16),
            //SizedBox(height: 10),
            Text(
              '${selectedUser.razonSocial ?? ''} - ${selectedUser.nombres ?? ''} ${selectedUser.apellidos ?? ''} - (${selectedUser.rol ?? ''})',
              style: TextStyle(color: MyColors.secondyColor, fontSize: 15),
            ),
            const SizedBox(height: 12),
          ],
        )
        : Container();
  }



  Widget addPaletPhoto() {
    final controller = Provider.of<TransfersCreateController>(context);

    return InkWell(
      onTap: controller.showAlertDialog,
      child: DottedBorder(
        dashPattern: [15, 5],
        color: MyColors.outline,
        strokeWidth: 2,
        borderType: BorderType.RRect,
        radius: const Radius.circular(10),
        child: SizedBox(
          width: double.infinity,
          height: 200,
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Mostrar la imagen de fondo si está disponible
              controller.imageFile != null
                  ? ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.file(
                  controller.imageFile,
                  fit: BoxFit.cover, // Ocupa toda la altura y ancho
                ),
              )

              // Contenido principal
                  : Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: const [
                    Icon(
                      Icons.photo,
                      size: 65,
                      color: Colors.grey,
                    ),
                    Text(
                      "Añadir foto del Pallet",
                      style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                    ),
                    Text("Siempre y cuando existan novedades")
                  ],
                ),
              ), // Contenedor vacío si no hay imagen

            ],
          ),
        ),
      ),
    );
  }


  Widget _checkboxSelectorPallets(Pallet pallet, int index) {
    // Verificar si el estado del pallet es "disponible"
    if (pallet.descEstado != "Disponible" &&
        pallet.descEstado != "Reclamado") {
      return SizedBox.shrink(); // Si no está disponible, no se muestra nada.
    }

    return Column(
      children: [
        Container(
          width: MediaQuery.of(context).size.width,
          margin: EdgeInsets.symmetric(vertical: 5, horizontal: 15),
          padding: EdgeInsets.all(2),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            color: Colors.white,
            boxShadow: const [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 8.0,
                offset: Offset(0, 0),
              ),
            ],
          ),
          child: Consumer<TransfersCreateController>(
              builder: (context, controller, child) {
                return ListTile(
                  leading: Image.asset('assets/img/pallet.png', width: 30, height: 30),
                  title: Text(pallet.descripcion ?? ''),
                  trailing: Checkbox(
                    activeColor: Colors.green,
                    value: pallet.isSelected,
                    onChanged: (bool value) {
                      setState(() {
                        controller.handleCheckboxChange(index, value ?? false, pallet); // Actualizar el estado del checkbox
                      });
                    },
                  ),
                );
              }
          ),
        ),
      ],
    );
  }

  /*
  Widget _cardImage(File imageFile, int numberFile) {
    return GestureDetector(
      onTap: () {
        _scrollController.showAlertDialog(numberFile);
      },
      child: imageFile != null
          ? Card(
        elevation: 3.0,
        child: Container(
          height: 100,
          width: MediaQuery.of(context).size.width * 0.26,
          child: Image.file(
            imageFile,
            fit: BoxFit.cover,
          ),
        ),
      )
          : Card(
        elevation: 3.0,
        child: Container(
          height: 140,
          width: MediaQuery.of(context).size.width * 0.26,
          child: Image(
            image: AssetImage('assets/img/add_image.png'),
          ),
        ),
      ),
    );
  }
  */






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

  Widget _buttonTransfer() {
    return Consumer<TransfersCreateController>(
      builder: (context, controller, child) {
        return Container(
          width: MediaQuery.of(context).size.width * 0.42,
          child: MaterialButton(
            height: 50,
            onPressed: () async {
              /*
            GetServerKey getServerKey = GetServerKey();
            String accessToken =
                await getServerKey.getServerKeyToken();
            print(accessToken);
             */
              // Imprimir los pallets seleccionados
              print("Palets seleccionados para enviar:");
              for (var pallet in controller.pallet) {
                print("ID: ${pallet.id}, Descripción: ${pallet.descripcion}");
              }
              if (controller.selectedUserId == null ||
                  controller.pallet.where((p) => p.isSelected).isEmpty
                  // || controller.imageFile == null // Esta linea obliga a que la imagen siempre se envie es decir que no sea null
              ) {
                //MySnackbar.show(context, "Para generar la transferencia, seleccione un usuario y al menos un pallet y una imagen");
                MySnackbar.show(context, "Para generar la transferencia, seleccione un usuario y al menos un pallet");
                return;
              }

              _alertConfirm("Confirmación", "¿Confirmar transferencia?", controller.enviarTransfer, "Si");


            },
            color: MyColors.secondyColor,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(50),
            ),
            child: Text("Transferir", style: TextStyle(color: Colors.white)),
          ),
        );
      }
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
