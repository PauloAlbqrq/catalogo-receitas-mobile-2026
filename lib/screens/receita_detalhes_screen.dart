import 'package:flutter/material.dart';
import '../models/receita.dart';

class ReceitaDetalhesScreen extends StatelessWidget {
  final Receita receita;

  const ReceitaDetalhesScreen({super.key, required this.receita});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(receita.titulo)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Chip(
                  avatar: const Icon(Icons.category, size: 18),
                  label: Text(receita.categoria),
                ),
                const SizedBox(width: 8),
                Chip(
                  avatar: const Icon(Icons.timer, size: 18),
                  label: Text('${receita.tempoPreparo} min'),
                ),
              ],
            ),
            const SizedBox(height: 28),
            Text(
              'Ingredientes',
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Text(
              receita.ingredientes,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 28),
            Text(
              'Modo de Preparo',
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Text(
              receita.modoPreparo,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ],
        ),
      ),
    );
  }
}
