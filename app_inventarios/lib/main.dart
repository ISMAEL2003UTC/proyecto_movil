
import 'package:app_inventarios/menu_principal.dart';
import 'package:flutter/material.dart';


void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Material App',
      initialRoute: '/',
      routes :{
        '/': (context) => MenuScreen(),
        //'/provincias/form': (context) => (),
        //'/provincias': (context) =>  (),
  
      }
    );
  }
}