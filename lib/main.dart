import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/receita_provider.dart';
import 'screens/login_screen.dart';

void main() {
  runApp(const CatalogoReceitasApp());
}

class CatalogoReceitasApp extends StatelessWidget {
  const CatalogoReceitasApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ReceitaProvider(),
      child: MaterialApp(
        title: 'Catálogo de Receitas',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorSchemeSeed: Colors.deepOrange,
          useMaterial3: true,
          brightness: Brightness.light,
        ),
        home: const LoginScreen(),
      ),
    );
  }
}
