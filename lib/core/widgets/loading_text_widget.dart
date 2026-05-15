import 'package:flutter/material.dart';

import 'package:bonilla_portal/core/utils/my_colors.dart';
import 'package:bonilla_portal/core/utils/utils.dart';

class LoadingTextWidget extends StatelessWidget {

  String? text;
  double? fontSize;

  LoadingTextWidget({Key? key, this.text, this.fontSize }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center,
      children: [
        CircularProgressIndicator(backgroundColor: MyColors.primarycolor,
          valueColor: AlwaysStoppedAnimation(MyColors.secondyColor),
          strokeWidth: 8,),
        textWidget(),
      ],
    ));

      
  }

  Widget textWidget(){
    return Container(
      //color: Colors.red,
      //width: double.infinity,
      //margin: EdgeInsets.symmetric(horizontal: 25, vertical: 15),
      padding: EdgeInsets.all(25),
      child: Text(
        text ?? '',
        textAlign: TextAlign.center,
        style: SafeGoogleFont (
            'Plus Jakarta Sans',
            fontSize: fontSize,
            fontWeight: FontWeight.w700,
            height: 1.4444444444,
            letterSpacing: 0.09,
            color: Color(0xff78828a)
        ),
      ),

    );
  }
}

