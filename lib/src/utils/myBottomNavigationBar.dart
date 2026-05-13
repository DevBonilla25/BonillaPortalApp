
import 'package:curved_navigation_bar/curved_navigation_bar.dart';
import 'package:flutter/material.dart';
import 'package:bonilla_portal/src/pages/Contact/client_contact_page.dart';
import '../pages/client/favorites/client_favorites_page.dart';
import '../pages/client/transfers/create/transfers_create_page.dart';
import '../pages/home/client_home_page.dart';
import 'my_colors.dart';
/*
class MyBottomNavigationBar extends StatefulWidget {
  const MyBottomNavigationBar({Key? key}) : super(key: key);

  @override
  State<MyBottomNavigationBar> createState() => _MyBottomNavigationBarState();
}

class _MyBottomNavigationBarState extends State<MyBottomNavigationBar> {
  int _selectedIndex = 0;

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });

    switch (index) {
      case 0:
        Navigator.pushNamedAndRemoveUntil(context, 'client/home', (route) => false);
        break;
      case 1:
        Navigator.pushNamed(context, 'client/orders/list');
        break;
      case 2:
        Navigator.pushNamed(context, 'client/favorites');
        break;
      default:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return CurvedNavigationBar(
      backgroundColor: Colors.transparent,
      height: 50,
      color: MyColors.secondyColor,
      animationDuration: const Duration(milliseconds: 300),
      items: [
        Icon(Icons.home_outlined, size: 25, color: Colors.white),
        Icon(Icons.shopping_cart, size: 25, color: Colors.white),
        Icon(Icons.favorite, size: 25, color: Colors.white),
      ],
      onTap: _onItemTapped,
      index: _selectedIndex,
    );
  }

}

 */
import 'package:flutter/material.dart';
import 'package:curved_navigation_bar/curved_navigation_bar.dart';

class BottomNavBar extends StatefulWidget {
  @override
  _BottomNavBarState createState() => _BottomNavBarState();
}

class _BottomNavBarState extends State<BottomNavBar> {
  int _selectedIndex = 0;
  final GlobalKey<CurvedNavigationBarState> _bottomNavigationKey = GlobalKey();

  final List<Widget> _pages = [
    ClientHomePage(),
    TransfersCreatePage(),
    ClientFavoritesPage(),
    ClientContactPage()
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_selectedIndex],
      bottomNavigationBar: CurvedNavigationBar(
        key: _bottomNavigationKey,
        index: _selectedIndex,
        height: 60.0,
        items: <Widget>[
          Icon(Icons.home, size: 30, color: Colors.white,),
          Icon(Icons.list, size: 30, color: Colors.white,),
          Icon(Icons.favorite, size: 30, color:Colors.white,),
          Icon(Icons.contact_page, size: 30, color:Colors.white,),
        ],
        color: MyColors.secondyColor,
        buttonBackgroundColor: MyColors.secondyColor,
        backgroundColor: Colors.transparent,
        animationCurve: Curves.linear,
        animationDuration: Duration(milliseconds: 600),
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        letIndexChange: (index) => true,
      ),
    );
  }
}
