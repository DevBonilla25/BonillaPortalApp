import 'package:flutter/material.dart';

import 'package:bonilla_portal/core/utils/my_colors.dart';

/// TabBar con fondo gris e indicador tipo píldora (estilo legacy).
class PillTabBar extends StatelessWidget {
  const PillTabBar({
    super.key,
    required this.controller,
    required this.tabs,
    this.margin = const EdgeInsets.only(top: 10, bottom: 20),
    this.horizontalPadding = 8,
    this.height = 45,
  });

  final TabController controller;
  final List<Tab> tabs;
  final EdgeInsets margin;
  final double horizontalPadding;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
      child: Container(
        margin: margin,
        height: height,
        decoration: BoxDecoration(
          //color: Colors.grey[300],
          borderRadius: BorderRadius.circular(25),
          border: Border.all(color: MyColors.secondyColor),
        ),
        child: TabBar(
          controller: controller,
          indicator: BoxDecoration(
            color: MyColors.secondyColor,
            borderRadius: BorderRadius.circular(25),
          ),
          indicatorSize: TabBarIndicatorSize.tab,
          dividerColor: Colors.transparent,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.black,
          labelStyle: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 13,
          ),
          unselectedLabelStyle: const TextStyle(
            fontWeight: FontWeight.w500,
            fontSize: 13,
          ),
          tabs: tabs,
        ),
      ),
    );
  }
}
