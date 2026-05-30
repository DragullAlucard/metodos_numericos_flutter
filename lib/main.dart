import 'package:flutter/material.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(const MetodosNumericosApp());
}

class MetodosNumericosApp extends StatefulWidget {
  const MetodosNumericosApp({super.key});

  @override
  State<MetodosNumericosApp> createState() => _MetodosNumericosAppState();
}

class _MetodosNumericosAppState extends State<MetodosNumericosApp> {
  bool modoOscuro = false;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Métodos Numéricos',
      debugShowCheckedModeBanner: false,
      themeMode: modoOscuro ? ThemeMode.dark : ThemeMode.light,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: HomeScreen(
        modoOscuro: modoOscuro,
        onCambiarTema: (valor) {
          setState(() {
            modoOscuro = valor;
          });
        },
      ),
    );
  }
}