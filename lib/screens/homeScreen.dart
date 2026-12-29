import 'package:flutter/material.dart';

class Homescreen extends StatelessWidget{
    const Homescreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          SizedBox(
            width: 260,
            child: ColoredBox(
              color: Color(0xFF1A1A22),
              child: Center(child: Text('Sidebar')),
            ),
          ),
          Expanded(
            child: Center(child: Text('Clip List')),
          ),
        ],
      ),
    );
  }
}