import 'package:flutter/material.dart';
import 'package:overtime_manager/screens/home_screen.dart';

void main() => runApp(OvertimeApp());

class OvertimeApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'مدیریت اضافه‌کاری',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.teal,
        visualDensity: VisualDensity.adaptivePlatformDensity,
        fontFamily: 'Vazir',
        scaffoldBackgroundColor: Colors.grey[50],
      ),
      locale: Locale('fa', 'IR'),
      home: HomeScreen(),
    );
  }
}
