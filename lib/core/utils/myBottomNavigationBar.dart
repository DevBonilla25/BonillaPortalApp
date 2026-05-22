
import 'package:curved_navigation_bar/curved_navigation_bar.dart';
import 'package:flutter/material.dart';
import 'package:bonilla_portal/features/catalog/presentation/catalog_home_page.dart';
import 'package:bonilla_portal/features/pallets/transfers/presentation/transfers_list_tab.dart';
import 'my_colors.dart';

class BottomNavBar extends StatefulWidget {
  @override
  _BottomNavBarState createState() => _BottomNavBarState();
}

class _BottomNavBarState extends State<BottomNavBar> {
  int _selectedIndex = 0;
  final GlobalKey<CurvedNavigationBarState> _bottomNavigationKey = GlobalKey();

  final List<Widget> _pages = [
    const CatalogHomePage(),
    const TransfersListTab(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_selectedIndex],
      bottomNavigationBar: CurvedNavigationBar(
        key: _bottomNavigationKey,
        index: _selectedIndex,
        height: 60.0,
        items: const <Widget>[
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
