import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:bonilla_portal/src/models/pallet.dart';
import 'package:bonilla_portal/src/utils/myBottomNavigationBar.dart';
import 'package:bonilla_portal/src/utils/my_colors.dart';
import 'package:bonilla_portal/src/widgets/no_data_widget.dart';

import 'client_favorites_controller.dart';



class ClientFavoritesPage extends StatefulWidget {
  const ClientFavoritesPage({Key? key}) : super(key: key);

  @override
  State<ClientFavoritesPage> createState() => _ClientFavoritesPageState();
}

class _ClientFavoritesPageState extends State<ClientFavoritesPage> {

  final ClientFavoritesController _con = ClientFavoritesController();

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
        title: const Text('Favoritos'),
      ),
      body: _con.selectedProducts.isNotEmpty
          ? ListView(
        children: _con.selectedProducts.map((Pallet pallet) {
          return _cardProduct(pallet);
        }).toList(),
      )
          : Center(child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
            children: [
              NoDataWidget(),
              Container(
                width: MediaQuery.of(context).size.width * 0.7,
                  child: Text('No has agregado productos a tu lista de favoritos',textAlign: TextAlign.center,)),
            ],
          )),
    );
  }

  Widget _cardProduct(Pallet pallet) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Row(
        children: [
          _imageProduct(pallet),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '',
                //pallet.name ?? '',
                style:  const TextStyle(
                    fontWeight: FontWeight.bold
                ),
              ),
              //const SizedBox(height: 10),
              //_addOrRemoveItem(product),
            ],
          ),
          // const Spacer(),
          // Column(
          //   children: [
          //     _testPrice(product),
          //     _iconDelete(product)
          //   ],
          // )
        ],
      ),
    );
  }

  Widget _iconDelete(Pallet pallet) {
    return IconButton(
        onPressed: () {
          _con.deleteItem(pallet);
        },
        icon: Icon(Icons.delete, color: MyColors.primarycolorDark,)
    );
  }


  Widget _imageProduct(Pallet pallet) {
    return Container(
      width: 100,
      height: 70,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
          borderRadius: const BorderRadius.all(Radius.circular(20)),
          color: MyColors.primaryOpacityColor
      ),
      child: FadeInImage(

        image: (pallet.image1 != null && pallet.image1!.isNotEmpty)
            ? NetworkImage(pallet.image1!)
            : const AssetImage('assets/img/pizza1.png') as ImageProvider,
        fit: BoxFit.contain,
        fadeInDuration: const Duration(milliseconds: 50),
        placeholder: const AssetImage('assets/img/no-image.png'),
      ),
    );
  }


  void refresh() {
    setState(() {});
  }
}
