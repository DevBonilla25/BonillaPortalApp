import 'package:bonilla_portal/core/utils/my_colors.dart';
import 'package:flutter/material.dart';

class NoDataWidget extends StatelessWidget {

  String? text;

  NoDataWidget({Key? key, this.text, }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.46,
      width: MediaQuery.of(context).size.width * 0.46,
      child: Column(
        children: [
          Image.asset('assets/img/no_items.png'),
          Container(
              width: MediaQuery.of(context).size.width * 1,
              child: Text(text ?? '',textAlign: TextAlign.center, style: TextStyle(color: MyColors.secondyColorOpacity, fontSize: 16),)),
        ],
      ),
    );
  }
}
