import 'package:flutter/material.dart';
import 'screens/converter_main_screen.dart';
import 'database/database.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Инициализация БД при запуске приложения
  try {
    await ConverterDatabase.database;
    print('✅ База данных успешно инициализирована');
  } catch (e) {
    print('❌ Ошибка инициализации БД: $e');
  }

  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Конвертер',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: ConverterMainScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}