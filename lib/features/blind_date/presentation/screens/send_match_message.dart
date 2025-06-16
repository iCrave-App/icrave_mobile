

import 'package:flutter/material.dart';
import 'package:icrave_mobile/utils/constants/crave_colors.dart';

import '../../data/date_details.dart';

class SendMatchMessage extends StatefulWidget {
    static const String path = "/sendmatchmessage";
  final Matche? data;
  const SendMatchMessage({super.key, this.data});

  @override
  State<SendMatchMessage> createState() => _SendMatchMessageState();
}

class _SendMatchMessageState extends State<SendMatchMessage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold( 
      backgroundColor: CraveColors.red.withOpacity(0.01),
      body: SingleChildScrollView( 
        child:Column( 
          
        )
      )
    );
  }
}