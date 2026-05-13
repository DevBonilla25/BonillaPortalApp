import 'package:bonilla_portal/src/pages/client/pallets/detail/pallets_detail_controller.dart';
import 'package:flutter/material.dart';
import 'package:bonilla_portal/src/utils/my_colors.dart';

import '../../../../models/pallet.dart';
import '../../../../utils/utils.dart';


class UserPalletsDetailPage extends StatefulWidget {

  final Pallet? pallet;

  const UserPalletsDetailPage({Key? key, this.pallet}) : super(key: key);

  @override
  State<UserPalletsDetailPage> createState() => _UserPalletsDetailPageState();
}

class _UserPalletsDetailPageState extends State<UserPalletsDetailPage> {

  final UserPalletsDetailController _con = UserPalletsDetailController();

  @override
  void initState() {
    // TODO: implement initState
    super.initState();

    /*
    SchedulerBinding.instance.addPostFrameCallback((timeStamp) {
      _con.init(context, refresh, widget.product);

    });

     */
  }
  @override
  Widget build(BuildContext context) {
    if (widget.pallet == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Detalle de pallet')),
        body: const Center(
          child: Text('Abre un pallet desde el catálogo para ver el detalle.'),
        ),
      );
    }
    return Scaffold(
      backgroundColor: Colors.white,
        appBar: AppBar(
          automaticallyImplyLeading: true,
          //iconTheme: IconThemeData(color: MyColors.secondyColor, size: 28), // Cambia el color del icono del menú aquí
          //backgroundColor: Colors.white,
          actions: [_help()],
        ),
      body: SingleChildScrollView(
        child: Column(
          //mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            //Stack(children: [_imageSlideshow(),_logoMarca()]),
            _sku(),
            _pagess(),
            _inform(),
            //_textNameAndFavorite(),
            //_address(),
            //_textDescription(),
            //_description(),
            //_priceAndWhatsapp()
          ],
        ),
      ),
    );
  }


  Widget _textNameAndFavorite() {
    return Column(
        children: [
          GestureDetector(
              //onTap: _con.addToBag,
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 10,vertical: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(' Agregar a Favoritos', style: TextStyle(color: MyColors.primaryOpacityColor)),
                    Icon(Icons.favorite_border, color: Colors.red,size: 20,),
                  ],
                ),
              ),
            ),
           Text(
               '',
             //_con.pallet?.name ?? '',
              //maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style:  TextStyle(
                  fontSize: 19,
                  //fontWeight: FontWeight.bold
              ),
            ),
        ],
      );
  }

  Widget _sku() {
    return // SKU
      Container(
        decoration: BoxDecoration (
          color: Color(0xFFEDECF2),
          //color: Color(0xfffefefe),
          borderRadius: BorderRadius.only (
            topLeft: Radius.circular(30),
            topRight: Radius.circular(30),
          ),
        ),
        child: Row(
          children: [
            Container(
              // vectorZgH (1:546)
              margin: EdgeInsets.fromLTRB(28, 20, 8.67, 20),
              width: 10.67,
              height: 13.33,
              child: Image.asset(
                'assets/img/vector.png',
                width: 10.67,
                height: 13.33,
              ),
            ),
            Text(
              // uttarpradeshindiagF7 (1:547)
              'SKU:  00658476',
              style: SafeGoogleFont (
                'Plus Jakarta Sans',
                fontSize: 14,
                fontWeight: FontWeight.w400,
                height: 1.5714285714,
                letterSpacing: 0.07,
                color: Color(0xff9ca4ab),
              ),
            ),
          ],
        ),
      );
  }

  Widget _pagess() {
    return Container(
      color: Color(0xFFEDECF2),
      child: Column(
        children: [
          // Nombre Product
          Container(
            //color: Colors.blueGrey,
            width: MediaQuery.of(context).size.width * 0.85,
            // tajmahalNrh (1:543)
            margin: EdgeInsets.fromLTRB(0, 0, 0, 8),
            child: Text(
              'Combo 12 Cerraduras Sobreponer Blindada Derecha + 1 Gratis. Kwikset',
              style: SafeGoogleFont (
                'Plus Jakarta Sans',
                fontSize: 15,
                fontWeight: FontWeight.w700,
                height: 1.5,
                letterSpacing: 0.14,
                color: Color(0xff111111),
              ),
            ),
          ),
          Container( child: _addOrRemoveItem()),
          Container(child: _buton(),),
          Container(
            //width: 313,
            //height: 136,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  // details2W1 (1:540)
                  margin: EdgeInsets.fromLTRB(0, 0, 0, 16),
                  child: Text(
                    'Details',
                    style: SafeGoogleFont (
                      'Plus Jakarta Sans',
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      height: 1.5,
                      letterSpacing: 0.08,
                      color: Color(0xff111111),
                    ),
                  ),
                ),
                Container(
                  margin: EdgeInsets.only(bottom: 50),
                  //color: Colors.yellow,
                  // loremipsumdolorsitametconsecte (1:539)
                  constraints: BoxConstraints (
                    maxWidth: 313,
                  ),
                  child: Text(
                    'Lorem ipsum dolor sit amet, consectetur adipiscing elit. Tortor ac leo lorem nisl. Viverra vulputate sodales quis et dui, lacus. Iaculis eu egestas leo egestas vel. Ultrices ut magna nulla facilisi commodo enim, orci feugiat pharetra. Id sagittis, ullamcorper turpis ultrices platea pharetra.',
                    style: SafeGoogleFont (
                      'Plus Jakarta Sans',
                      fontSize: 14,
                      fontWeight: FontWeight.w400,
                      height: 2,
                      letterSpacing: 0.07,
                      color: Color(0xff111111),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _inform() {
    return Column(
      children: [
        Container(
          //color: Color(0xFFEDECF2),
          color: Colors.white,
          child: ExpansionTile(
            title: Text('Descripción'),
            children: [
              Container(
                  color: Color(0xFFEDECF2),
                  padding: EdgeInsets.all(20),
                  alignment: Alignment.centerLeft,
                  //width: MediaQuery.of(context).size.width * 0.9,
                  child: Text('Presentación ',style: SafeGoogleFont (
                    'Plus Jakarta Sans',
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                    height: 2,
                    letterSpacing: 0.07,
                    color: Color(0xff111111),
                  ),)),
            ],
          ),
        ),
        Divider(height: 1,),
        Container(
          //color: Color(0xFFEDECF2),
          color: Colors.white,
          child: ExpansionTile(
            title: Text('Información del producto'),
            children: [
              Container(
                alignment: Alignment.centerLeft, // Alineación a la izquierda
                //color: Colors.white, // Color del contenedor
                child:  Row(children: [
                  Container(
                      color: Color(0xFFEDECF2),
                    padding: EdgeInsets.all(20),
                      width: MediaQuery.of(context).size.width * 0.4,
                    child: Text('Presentación  ')),
                  Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20.0),
                      child: Text('Presentación ', style: SafeGoogleFont (
                        'Plus Jakarta Sans',
                        fontSize: 14,
                        fontWeight: FontWeight.w400,
                        height: 2,
                        letterSpacing: 0.07,
                        color: Color(0xff111111),
                      ),),
                    ),])
              ),
            ],
          ),
        ),
        Container(
          //color: Color(0xFFEDECF2),
          color: Colors.white,
          child: ExpansionTile(
            title: Text('Atributos'),
            children: [
              Container(
                alignment: Alignment.centerLeft, // Alineación a la izquierda
                //color: Colors.white, // Color del contenedor
                child:  Row(children: [
                  Container(
                      color: Color(0xFFEDECF2),
                    padding: EdgeInsets.all(20),
                      width: MediaQuery.of(context).size.width * 0.4,
                    child: Text('Presentación  ')),
                  Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20.0),
                      child: Text('Presentación ', style: SafeGoogleFont (
                        'Plus Jakarta Sans',
                        fontSize: 14,
                        fontWeight: FontWeight.w400,
                        height: 2,
                        letterSpacing: 0.07,
                        color: Color(0xff111111),
                      ),),
                    ),])
              ),
            ],
          ),
        ),
        Container(
          //color: Color(0xFFEDECF2),
          color: Colors.white,
          child: ExpansionTile(
            title: Text('Garantía'),
            children: [
              Container(
                alignment: Alignment.centerLeft, // Alineación a la izquierda
                //color: Colors.white, // Color del contenedor
                child:  Row(children: [
                  Container(
                      color: Color(0xFFEDECF2),
                    padding: EdgeInsets.all(20),
                      width: MediaQuery.of(context).size.width * 0.4,
                    child: Text('Presentación  ')),
                  Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20.0),
                      child: Text('Presentación ', style: SafeGoogleFont (
                        'Plus Jakarta Sans',
                        fontSize: 14,
                        fontWeight: FontWeight.w400,
                        height: 2,
                        letterSpacing: 0.07,
                        color: Color(0xff111111),
                      ),),
                    ),])
              ),
            ],
          ),
        ),
        Container(
          //color: Color(0xFFEDECF2),
          color: Colors.white,
          child: ExpansionTile(
            title: Text('Devoluciones'),
            children: [
              Container(
                alignment: Alignment.centerLeft, // Alineación a la izquierda
                //color: Colors.white, // Color del contenedor
                child:  Row(children: [
                  Container(
                      color: Color(0xFFEDECF2),
                    padding: EdgeInsets.all(20),
                      width: MediaQuery.of(context).size.width * 0.4,
                    child: Text('Presentación ')),
                  Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20.0),
                      child: Text('Presentación ', style: SafeGoogleFont (
                        'Plus Jakarta Sans',
                        fontSize: 14,
                        fontWeight: FontWeight.w400,
                        height: 2,
                        letterSpacing: 0.07,
                        color: Color(0xff111111),
                      ),),
                    ),])
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _coments() {
    return Column(
      children: [
        Container(
          // reviewwCy (1:552)
          margin: EdgeInsets.fromLTRB(24, 0, 4, 14),
          width: double.infinity,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                // titleGW9 (1:553)
                margin: EdgeInsets.fromLTRB(0, 0, 0, 16),
                width: double.infinity,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                      // reviewsDAV (1:554)
                      margin: EdgeInsets.fromLTRB(0, 0, 200, 0),
                      child: Text(
                        'Reviews',
                        style: SafeGoogleFont (
                          'Plus Jakarta Sans',
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          height: 1.5,
                          letterSpacing: 0.08,
                          color: Color(0xff111111),
                        ),
                      ),
                    ),
                    Text(
                      // seeallJSq (1:555)
                      'See all',
                      style: SafeGoogleFont (
                        'Plus Jakarta Sans',
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        height: 1.5714285714,
                        letterSpacing: 0.07,
                        color: Color(0xff009b8d),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                // list3QR (1:556)
                width: double.infinity,
                height: 130,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      // imagebRw (1:557)
                      margin: EdgeInsets.fromLTRB(0, 0, 16, 0),
                      width: 45,
                      height: 45,
                      child: Image.asset(
                        'assets/img/image.png',
                        width: 45,
                        height: 45,
                      ),
                    ),
                    Container(
                      // descriptionVnD (1:560)
                      width: 266,
                      height: double.infinity,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Container(
                            // group1000003199e9K (1:562)
                            width: double.infinity,
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Container(
                                  // jhonekenoadyzU5 (1:563)
                                  margin: EdgeInsets.fromLTRB(0, 0, 35, 0),
                                  child: Text(
                                    'Jhone Kenoady',
                                    style: SafeGoogleFont (
                                      'Plus Jakarta Sans',
                                      fontSize: 18,
                                      fontWeight: FontWeight.w600,
                                      height: 1.4444444444,
                                      letterSpacing: 0.09,
                                      color: Color(0xff111111),
                                    ),
                                  ),
                                ),
                                Text(
                                  // nov2022Vvd (1:564)
                                  '23 Nov 2022',
                                  style: SafeGoogleFont (
                                    'Plus Jakarta Sans',
                                    fontSize: 14,
                                    fontWeight: FontWeight.w400,
                                    height: 1.5714285714,
                                    letterSpacing: 0.07,
                                    color: Color(0xff9ca4ab),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            // autogroupp2sf3BT (h4uzhHqRtZE7owejpP2sF)
                            padding: EdgeInsets.fromLTRB(0, 8, 0, 0),
                            width: double.infinity,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  // ratingsB2m (1:565)
                                  margin: EdgeInsets.fromLTRB(0, 0, 0, 16),
                                  padding: EdgeInsets.fromLTRB(0, 0.3, 0, 0.28),
                                  child: Row(
                                    crossAxisAlignment: CrossAxisAlignment.center,
                                    children: [
                                      Container(
                                        // iconstarsgH (1:566)
                                        width: 14,
                                        height: 13.42,
                                        child: Image.asset(
                                          'assets/img/icon-star-L2h.png',
                                          width: 14,
                                          height: 13.42,
                                        ),
                                      ),
                                      SizedBox(
                                        width: 8,
                                      ),
                                      Container(
                                        // iconstarBS5 (1:568)
                                        width: 14,
                                        height: 13.42,
                                        child: Image.asset(
                                          'assets/img/icon-star-bu7.png',
                                          width: 14,
                                          height: 13.42,
                                        ),
                                      ),
                                      SizedBox(
                                        width: 8,
                                      ),
                                      Container(
                                        // iconstarh9X (1:570)
                                        width: 14,
                                        height: 13.42,
                                        child: Image.asset(
                                          'assets/img/icon-star-nrh.png',
                                          width: 14,
                                          height: 13.42,
                                        ),
                                      ),
                                      SizedBox(
                                        width: 8,
                                      ),
                                      Container(
                                        // iconstard3B (1:572)
                                        width: 14,
                                        height: 13.42,
                                        child: Image.asset(
                                          'assets/img/icon-star-Wtd.png',
                                          width: 14,
                                          height: 13.42,
                                        ),
                                      ),
                                      SizedBox(
                                        width: 8,
                                      ),
                                      Container(
                                        // iconstarLTP (1:574)
                                        width: 14,
                                        height: 13.42,
                                        child: Image.asset(
                                          'assets/img/icon-star.png',
                                          width: 14,
                                          height: 13.42,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  // ametminimmollitnondeseruntulla (1:561)
                                  constraints: BoxConstraints (
                                    maxWidth: 266,
                                  ),
                                  child: Text(
                                    'Amet minim mollit non deserunt ullamco est sit aliqua dolor do amet sint. Velit officia consequat duis enim velit mollit.',
                                    style: SafeGoogleFont (
                                      'Plus Jakarta Sans',
                                      fontSize: 14,
                                      fontWeight: FontWeight.w400,
                                      height: 1.5714285714,
                                      letterSpacing: 0.07,
                                      color: Color(0xff111111),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Container(
          // priceandactionwxy (1:576)
          padding: EdgeInsets.fromLTRB(24, 22, 24, 22),
          width: double.infinity,
          height: 90,
          decoration: BoxDecoration (
            //color: Colors.orange,
            color: Color(0xfffefefe),
          ),
          child: Container(
            // contentfty (1:578)
            width: double.infinity,
            height: double.infinity,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  // personRdF (1:579)
                  margin: EdgeInsets.fromLTRB(0, 0, 43, 0),
                  child: RichText(
                    text: TextSpan(
                      style: SafeGoogleFont (
                        'Plus Jakarta Sans',
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        height: 1.4,
                        letterSpacing: 0.1,
                        color: Color(0xff111111),
                      ),
                      children: [
                        TextSpan(
                          text: '\$32 ',
                          style: SafeGoogleFont (
                            'Plus Jakarta Sans',
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                            height: 1.4,
                            letterSpacing: 0.1,
                            color: Color(0xff111111),
                          ),
                        ),
                        TextSpan(
                          text: '/ Person',
                          style: SafeGoogleFont (
                            'Plus Jakarta Sans',
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            height: 1.5,
                            letterSpacing: 0.08,
                            color: Color(0xff78828a),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Container(
                  // label32M (I1:580;23:221)
                  width: 178,
                  height: double.infinity,
                  decoration: BoxDecoration (
                    color: Color(0xff7c73c3),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Center(
                    child: Text(
                      'Book Now',
                      style: SafeGoogleFont (
                        'Poppins',
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        height: 1.5714285714,
                        letterSpacing: 0.07,
                        color: Color(0xffffffff),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _description() {
    return Container(
      alignment: Alignment.centerLeft,
      margin: const EdgeInsets.only(right: 30, left: 30),
      child: Text(
        _con.pallet?.descripcion ?? '',
        //maxLines: 4,
        //overflow: TextOverflow.ellipsis,
        style:  TextStyle(
          fontSize: 16,
          color: MyColors.primaryOpacityColor
      ),
      ),
    );
  }

  Widget _textDescription() {
    return Container(
      alignment: Alignment.centerLeft,
      margin: const EdgeInsets.only(right: 30, left: 30),
      child: Text(
        'Descripción',
        style:  TextStyle(
            fontSize: 18,
            //fontWeight: FontWeight.bold
        ),
      ),

    );
  }

  Widget _address() {
    return Container(
      alignment: Alignment.centerLeft,
      margin: const EdgeInsets.only(right: 20, left: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                  child: Icon(
                    Icons.location_on_outlined, color: MyColors.primarycolorDark, size: 20,
                  )
              ),
              Container(
                width: MediaQuery.of(context).size.width * 0.5,
                child: Text(
                  '',
                //_con.product?.address ?? '',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style:  TextStyle(
                    color: MyColors.primaryOpacityColor,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),InkWell(
            onTap: () {
              //launch(_con.product.location);
            },
            child: Row(
              children: [
                Icon(Icons.my_location, color: Colors.red, size:20,),
                Text(
                  ' Google Map',
                  //_con.product?.address ?? '',
                  style:  TextStyle(
                    color: MyColors.primaryOpacityColor,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),

    );
  }

  Widget _buttonShoppingBag() {
    return Container(
      margin: const EdgeInsets.only(left: 30, right: 30, top: 30, bottom: 30),
      child: ElevatedButton(
        onPressed: () {},
        style: ElevatedButton.styleFrom(
          backgroundColor: MyColors.primarycolor,
          padding: const EdgeInsets.symmetric(vertical: 5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12)
          )
        ),
        child: Stack(
          children: [
            Align(
              alignment: Alignment.center,
              child: Container(
                height: 50,
                alignment: Alignment.center,
                child: const Text(
                  'AÑADIR A LA CESTA',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold
                  ),
                ),
              ),
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: Container(
                margin: const EdgeInsets.only(left: 50,top: 5),
                height: 35,
                child: Image.asset('assets/img/bag_shop.png'),
              ),
            )
          ],
        ),
      ),
    );
  }


  Widget _standarDelivery() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 30, vertical: 10),
      child: Row(
        children: [
          Image.asset(
            'assets/img/buy-shopping-store.png',
            height: 17,
          ),
          const SizedBox(width: 7,), //SEPARA LOS ELEMENTOS CON PIXELES
          const Text(
            'Reserva Standar',
            style: TextStyle(
              fontSize: 12,
              color: Colors.green
            ),
          )
        ],
      ),
    );
  }

  Widget _addOrRemoveItem() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 17),
      child: Row(
        children: [
          //IconButton(onPressed: _con.addItem, icon: Icon(Icons.add_circle_outline, color: MyColors.primarycolor, size: 30,)),
          Text(
            '${_con.counter}',
            style: SafeGoogleFont (
              'Plus Jakarta Sans',
              fontSize: 20,
              fontWeight: FontWeight.w600,
              height: 1.4,
              letterSpacing: 0.1,
              color: Color(0xff111111),
            ),
          ),
          IconButton(
              onPressed: () {},
              icon: Icon(Icons.remove_circle_outline,
                color: MyColors.primarycolor,
                size: 30,
              )
          ),
          const Spacer(),
          Container(
            margin: const EdgeInsets.only(right: 10),
            child: Text(
              '${_con.productPrice ?? 0}\$',
              style: SafeGoogleFont (
                'Plus Jakarta Sans',
                fontSize: 20,
                fontWeight: FontWeight.w600,
                height: 1.4,
                letterSpacing: 0.1,
                color: Color(0xff111111),
              ),
            ),
          )
        ],
      ),
    );
  }

  Widget _buton() {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          minimumSize: Size(double.infinity, 45), // put the width and height you want, standard ones are 64, 40
        ),
        onPressed: () {
          Navigator.of(context).pop();},
        child: Text('Agregar al carrito'),
      ),
    );
  }
  /*

  Widget _imageSlideshow() {
    return ClipRRect(
      //borderRadius: BorderRadius.circular(20),
      child: ImageSlideshow(
        width: double.infinity, //OCUPA TODO EL ANCHO DE LA IMAGEN
        // el MEDIAQUERY ES PARA LOS DIFERENTES DIMENSIONES DE LOS TELEFONOS
        height: MediaQuery.of(context).size.height * 0.3 ,
        //height: 200,
        initialPage: 0,
        indicatorColor: MyColors.primarycolor,
        indicatorBottomPadding: 5,
        indicatorBackgroundColor: MyColors.secondyColor,
        children: [
          FadeInImage(
            image: _con.pallet?.image1 != null
                ? NetworkImage(_con.pallet.image1)
                : const AssetImage('assets/img/1.png'),
            fit: BoxFit.contain, // o tambien puede ser fill, pero mejor cover
            fadeInDuration: const Duration(milliseconds: 50),
            placeholder: const AssetImage('assets/img/no-image.png'),
          ),FadeInImage(
            image: _con.pallet?.image2 != null
                ? NetworkImage(_con.pallet.image2)
                : const AssetImage('assets/img/2.png'),
            fit: BoxFit.contain,// o tambien puede ser fill, pero mejor cover
            fadeInDuration: const Duration(milliseconds: 50),
            placeholder: const AssetImage('assets/img/no-image.png'),
          ),FadeInImage(
            image: _con.pallet?.image3 != null
                ? NetworkImage(_con.pallet.image3)
                : const AssetImage('assets/img/3.png'),
            fit: BoxFit.contain,// o tambien puede ser fill, pero mejor cover
            fadeInDuration: const Duration(milliseconds: 50),
            placeholder: const AssetImage('assets/img/no-image.png'),
          ),
        ],
        onPageChanged: (value) {
          print('Page changed: $value');
        },
        autoPlayInterval: 10000,
        isLoop: true,
      ),
    );
  }



  Widget build(BuildContext context) {
    double baseWidth = 375;
    double fem = MediaQuery.of(context).size.width / baseWidth;
    double ffem = fem * 0.97;
    return Scaffold(
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(60.0),
        //preferredSize: Size.fromHeight(140),
        child: AppBar(
          automaticallyImplyLeading: true,
          iconTheme: IconThemeData(color: MyColors.secondyColor, size: 28), // Cambia el color del icono del menú aquí
          backgroundColor: Colors.transparent,
          actions: [ _help()],
        ),
      ),
      body: SingleChildScrollView(
        child: Container(
          // vacationdetailsG3f (1:523)
          //width: double.infinity,
          decoration: BoxDecoration (color: Colors.white),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                color: Colors.orange,
                // autogroupjmw5Auj (h4toZcMu1vdf9MrWCjmW5)
                //margin: EdgeInsets.fromLTRB(0, 0, 0, 0),
                width: double.infinity,
                height: 396,
                child: Stack(
                  children: [
                    Positioned(
                      // rectangle22472gt5 (1:524)
                      left: 0,
                      top: 0,
                      child: Align(
                        child: SizedBox(
                          width: 375,
                          height: 400,
                          child: Container(
                            color: Colors.white,
                            child: Container(
                              margin: EdgeInsets.all(70),
                              decoration: BoxDecoration (
                                //color: Colors.white,
                                image: DecorationImage (
                                  fit: BoxFit.cover,
                                  image: AssetImage (
                                    'assets/img/1.png',
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      // sliderBrm (1:534)
                      left: 160,
                      top: 57,
                      child: Container(
                        width: 56,
                        height: 8,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Container(
                              // dotWe9 (1:535)
                              width: 24,
                              height: 8,
                              decoration: BoxDecoration (
                                borderRadius: BorderRadius.circular(100),
                                //color: Colors.red,
                                color: Color(0xff009b8d),
                              ),
                            ),
                            SizedBox(
                              width: 8,
                            ),
                            Container(
                              // dotqwK (1:536)
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration (
                                borderRadius: BorderRadius.circular(4),
                                color: Color(0xffd1d8dd),
                              ),
                            ),
                            SizedBox(
                              width: 8,
                            ),
                            Container(
                              // dotNRT (1:537)
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration (
                                borderRadius: BorderRadius.circular(4),
                                color: Color(0xffd1d8dd),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Positioned(
                      left: 10,
                      top: 255,
                      child: Container(
                        // wishlistocZ (1:551)
                        width: 65,
                        height: 65,
                        decoration: BoxDecoration (
                          //color: Colors.blueAccent,
                            color: Color(0xfffefefe),
                            borderRadius: BorderRadius.circular(30)
                        ),
                        child: Image.asset(
                          'assets/img/logo5.png',
                          width: 40,
                          height: 40,
                        ),
                      ),
                    ),
                    Positioned(
                      // rectangle22473JY5 (1:533)
                      left: 0,
                      top: 347,
                      child: Align(
                        child: SizedBox(
                          width: 375,
                          height: 51,
                          child: Container(
                            decoration: BoxDecoration (
                              color: Colors.blueAccent,
                              //color: Color(0xfffefefe),
                              borderRadius: BorderRadius.only (
                                topLeft: Radius.circular(30),
                                topRight: Radius.circular(30),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              // SKU
              Container(
                width: 327,
                height: 40,
                child: Container(
                  // aboutr7f (1:542)
                  margin: EdgeInsets.fromLTRB(0, 0, 36.67, 0),
                  width: 250.33,
                  height: double.infinity,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        // detail6Xo (1:544)
                        width: double.infinity,
                        height: 20,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Container(
                              // group1000003528r1B (1:545)
                              margin: EdgeInsets.fromLTRB(0, 0, 8, 0),
                              height: double.infinity,
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Container(
                                    // vectorZgH (1:546)
                                    margin: EdgeInsets.fromLTRB(0, 0, 8.67, 0),
                                    width: 10.67,
                                    height: 13.33,
                                    child: Image.asset(
                                      'assets/img/vector.png',
                                      width: 10.67,
                                      height: 13.33,
                                    ),
                                  ),
                                  Text(
                                    // uttarpradeshindiagF7 (1:547)
                                    'SKU:  00658476',
                                    style: SafeGoogleFont (
                                      'Plus Jakarta Sans',
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                      height: 1.6666666667,
                                      letterSpacing: 0.06,
                                      color: Color(0xff434e58),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              // Nombre Product
              Container(
                //color: Colors.blueGrey,
                width: MediaQuery.of(context).size.width * 0.85,
                // tajmahalNrh (1:543)
                margin: EdgeInsets.fromLTRB(0, 0, 0, 8),
                child: Text(
                  'Combo 12 Cerraduras Sobreponer Blindada Derecha + 1 Gratis. Kwikset',
                  style: SafeGoogleFont (
                    'Plus Jakarta Sans',
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    height: 1.5,
                    letterSpacing: 0.14,
                    color: Color(0xff111111),
                  ),
                ),
              ),
              Container( child: _addOrRemoveItem()),
              Container(
                //width: 313,
                //height: 136,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      // details2W1 (1:540)
                      margin: EdgeInsets.fromLTRB(0, 0, 0, 16),
                      child: Text(
                        'Details',
                        style: SafeGoogleFont (
                          'Plus Jakarta Sans',
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          height: 1.5,
                          letterSpacing: 0.08,
                          color: Color(0xff111111),
                        ),
                      ),
                    ),
                    Container(
                      //color: Colors.yellow,
                      // loremipsumdolorsitametconsecte (1:539)
                      constraints: BoxConstraints (
                        maxWidth: 313,
                      ),
                      child: Text(
                        'Lorem ipsum dolor sit amet, consectetur adipiscing elit. Tortor ac leo lorem nisl. Viverra vulputate sodales quis et dui, lacus. Iaculis eu egestas leo egestas vel. Ultrices ut magna nulla facilisi commodo enim, orci feugiat pharetra. Id sagittis, ullamcorper turpis ultrices platea pharetra.',
                        style: SafeGoogleFont (
                          'Plus Jakarta Sans',
                          fontSize: 14,
                          fontWeight: FontWeight.w400,
                          height: 2,
                          letterSpacing: 0.07,
                          color: Color(0xff111111),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                // reviewwCy (1:552)
                margin: EdgeInsets.fromLTRB(24, 0, 24, 14),
                width: double.infinity,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                      // titleGW9 (1:553)
                      margin: EdgeInsets.fromLTRB(0, 0, 0, 16),
                      width: double.infinity,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Container(
                            // reviewsDAV (1:554)
                            margin: EdgeInsets.fromLTRB(0, 0, 217, 0),
                            child: Text(
                              'Reviews',
                              style: SafeGoogleFont (
                                'Plus Jakarta Sans',
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                height: 1.5,
                                letterSpacing: 0.08,
                                color: Color(0xff111111),
                              ),
                            ),
                          ),
                          Text(
                            // seeallJSq (1:555)
                            'See all',
                            style: SafeGoogleFont (
                              'Plus Jakarta Sans',
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              height: 1.5714285714,
                              letterSpacing: 0.07,
                              color: Color(0xff009b8d),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      // list3QR (1:556)
                      width: double.infinity,
                      height: 130,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            // imagebRw (1:557)
                            margin: EdgeInsets.fromLTRB(0, 0, 16, 0),
                            width: 45,
                            height: 45,
                            child: Image.asset(
                              'assets/img/image.png',
                              width: 45,
                              height: 45,
                            ),
                          ),
                          Container(
                            // descriptionVnD (1:560)
                            width: 266,
                            height: double.infinity,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Container(
                                  // group1000003199e9K (1:562)
                                  width: double.infinity,
                                  child: Row(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Container(
                                        // jhonekenoadyzU5 (1:563)
                                        margin: EdgeInsets.fromLTRB(0, 0, 48, 0),
                                        child: Text(
                                          'Jhone Kenoady',
                                          style: SafeGoogleFont (
                                            'Plus Jakarta Sans',
                                            fontSize: 18,
                                            fontWeight: FontWeight.w600,
                                            height: 1.4444444444,
                                            letterSpacing: 0.09,
                                            color: Color(0xff111111),
                                          ),
                                        ),
                                      ),
                                      Text(
                                        // nov2022Vvd (1:564)
                                        '23 Nov 2022',
                                        style: SafeGoogleFont (
                                          'Plus Jakarta Sans',
                                          fontSize: 14,
                                          fontWeight: FontWeight.w400,
                                          height: 1.5714285714,
                                          letterSpacing: 0.07,
                                          color: Color(0xff9ca4ab),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  // autogroupp2sf3BT (h4uzhHqRtZE7owejpP2sF)
                                  padding: EdgeInsets.fromLTRB(0, 8, 0, 0),
                                  width: double.infinity,
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Container(
                                        // ratingsB2m (1:565)
                                        margin: EdgeInsets.fromLTRB(0, 0, 0, 16),
                                        padding: EdgeInsets.fromLTRB(0, 0.3, 0, 0.28),
                                        child: Row(
                                          crossAxisAlignment: CrossAxisAlignment.center,
                                          children: [
                                            Container(
                                              // iconstarsgH (1:566)
                                              width: 14,
                                              height: 13.42,
                                              child: Image.asset(
                                                'assets/img/icon-star-L2h.png',
                                                width: 14,
                                                height: 13.42,
                                              ),
                                            ),
                                            SizedBox(
                                              width: 8,
                                            ),
                                            Container(
                                              // iconstarBS5 (1:568)
                                              width: 14,
                                              height: 13.42,
                                              child: Image.asset(
                                                'assets/img/icon-star-bu7.png',
                                                width: 14,
                                                height: 13.42,
                                              ),
                                            ),
                                            SizedBox(
                                              width: 8,
                                            ),
                                            Container(
                                              // iconstarh9X (1:570)
                                              width: 14,
                                              height: 13.42,
                                              child: Image.asset(
                                                'assets/img/icon-star-nrh.png',
                                                width: 14,
                                                height: 13.42,
                                              ),
                                            ),
                                            SizedBox(
                                              width: 8,
                                            ),
                                            Container(
                                              // iconstard3B (1:572)
                                              width: 14,
                                              height: 13.42,
                                              child: Image.asset(
                                                'assets/img/icon-star-Wtd.png',
                                                width: 14,
                                                height: 13.42,
                                              ),
                                            ),
                                            SizedBox(
                                              width: 8,
                                            ),
                                            Container(
                                              // iconstarLTP (1:574)
                                              width: 14,
                                              height: 13.42,
                                              child: Image.asset(
                                                'assets/img/icon-star.png',
                                                width: 14,
                                                height: 13.42,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Container(
                                        // ametminimmollitnondeseruntulla (1:561)
                                        constraints: BoxConstraints (
                                          maxWidth: 266,
                                        ),
                                        child: Text(
                                          'Amet minim mollit non deserunt ullamco est sit aliqua dolor do amet sint. Velit officia consequat duis enim velit mollit.',
                                          style: SafeGoogleFont (
                                            'Plus Jakarta Sans',
                                            fontSize: 14,
                                            fontWeight: FontWeight.w400,
                                            height: 1.5714285714,
                                            letterSpacing: 0.07,
                                            color: Color(0xff111111),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                // priceandactionwxy (1:576)
                padding: EdgeInsets.fromLTRB(24, 22, 24, 22),
                width: double.infinity,
                height: 90,
                decoration: BoxDecoration (
                  //color: Colors.orange,
                  color: Color(0xfffefefe),
                ),
                child: Container(
                  // contentfty (1:578)
                  width: double.infinity,
                  height: double.infinity,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Container(
                        // personRdF (1:579)
                        margin: EdgeInsets.fromLTRB(0, 0, 43, 0),
                        child: RichText(
                          text: TextSpan(
                            style: SafeGoogleFont (
                              'Plus Jakarta Sans',
                              fontSize: 20,
                              fontWeight: FontWeight.w600,
                              height: 1.4,
                              letterSpacing: 0.1,
                              color: Color(0xff111111),
                            ),
                            children: [
                              TextSpan(
                                text: '\$32 ',
                                style: SafeGoogleFont (
                                  'Plus Jakarta Sans',
                                  fontSize: 20,
                                  fontWeight: FontWeight.w600,
                                  height: 1.4,
                                  letterSpacing: 0.1,
                                  color: Color(0xff111111),
                                ),
                              ),
                              TextSpan(
                                text: '/ Person',
                                style: SafeGoogleFont (
                                  'Plus Jakarta Sans',
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                  height: 1.5,
                                  letterSpacing: 0.08,
                                  color: Color(0xff78828a),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Container(
                        // label32M (I1:580;23:221)
                        width: 178,
                        height: double.infinity,
                        decoration: BoxDecoration (
                          color: Color(0xff7c73c3),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Center(
                          child: Text(
                            'Book Now',
                            style: SafeGoogleFont (
                              'Poppins',
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              height: 1.5714285714,
                              letterSpacing: 0.07,
                              color: Color(0xffffffff),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }


   */

  Widget _logoMarca() {
    return Positioned(
      left: 20,
      top: 170,
      child: Container(
        // wishlistocZ (1:551)
        width: 65,
        height: 65,
        decoration: BoxDecoration (
          //color: Colors.blueAccent,
            //color: Color(0xFFEDECF2),
            borderRadius: BorderRadius.circular(30)
        ),
        child: Image.asset(
          'assets/img/logo5.png',
          width: 40,
          height: 40,
        ),
      ),
    );
  }

  Widget _help() {
    return
      //GestureDetector(onTap: _con.addToBag, child: Container(margin: EdgeInsets.only(right: 20), width: 35, height: 35, child: Image.asset('assets/img/wishlist.png')));
      IconButton(onPressed: (){}, icon: Icon(Icons.favorite_outlined, color: Colors.redAccent,),iconSize: 26,);
  }

  Widget _espandeTitle() {
    return ListView(
      children: <Widget>[
        ExpansionTile(
          title: Text('Título 1'),
          children: <Widget>[
            DataTable(
              columns: <DataColumn>[
                DataColumn(label: Text('Columna 1')),
                DataColumn(label: Text('Columna 2')),
              ],
              rows: <DataRow>[
                DataRow(cells: <DataCell>[
                  DataCell(Text('Dato 1')),
                  DataCell(Text('Dato 2')),
                ]),
                DataRow(cells: <DataCell>[
                  DataCell(Text('Dato 3')),
                  DataCell(Text('Dato 4')),
                ]),
                // Agrega más filas según sea necesario
              ],
            ),
          ],
        ),
        ExpansionTile(
          title: Text('Título 2'),
          children: <Widget>[
            // Contenido de la tabla para el Título 2
          ],
        ),
        // Agrega más ExpansionTiles según sea necesario
      ],
    );
  }

  /*
  Widget _addOrRemoveItem( ) {
    return Material(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          GestureDetector(
            onTap: () {
              //_con.removeItem(product);
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              child:IconButton(onPressed: () {},icon: Icon(Icons.remove_circle, color: MyColors.primarycolor, size: 40,),
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 80, vertical: 10),
            decoration: BoxDecoration(border: Border.all(color: MyColors.secondyColor)),
            child: Text('1',),
            //child: Text('${product?.quantity ?? 1}',),
          ),
          GestureDetector(
            onTap: () {
              //_con.addItem(product);
            },
            child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                child:IconButton(onPressed: () {},icon: Icon(Icons.add_circle, color: MyColors.secondyColor, size: 35,),)
            ),
          ),
        ],
      ),
    );
  }



   */

  void refresh() {
    setState(() {
  });}
}
