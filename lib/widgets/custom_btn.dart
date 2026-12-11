import 'package:flutter/material.dart';

Widget customBtn({
  bool isStadium = false,
  required String btnVar,
  Color btnColor = Colors.orange,
  Color txtColor = Colors.white,
  required VoidCallback onTapFunction,
}) {
  return InkWell(
    onTap: () {
      onTapFunction();
    },
    child: Container(
      width: isStadium ? 180 : 70,
      height: isStadium ? 70 : 70,
      decoration: BoxDecoration(
        color: btnColor,
        borderRadius: const BorderRadius.all(Radius.circular(50)),
      ),
      child: Padding(
        padding: EdgeInsets.only(
          left: isStadium ? 24 : 23,
          top: isStadium ? 14 : 15,
        ),
        child: Text(btnVar, style: TextStyle(color: txtColor, fontSize: 32)),
      ),
    ),
  );
}
