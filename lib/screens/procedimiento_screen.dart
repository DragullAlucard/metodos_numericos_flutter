import 'package:flutter/material.dart';
import '../logic/procedimiento_paso.dart';

class ProcedimientoScreen extends StatelessWidget {
  final String titulo;
  final List<ProcedimientoPaso> pasos;
  final bool esPremium;

  const ProcedimientoScreen({
    super.key,
    required this.titulo,
    required this.pasos,
    this.esPremium = false,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      appBar: AppBar(
        title: Text(titulo),
        centerTitle: true,
      ),
      body: SafeArea(
        child: _contenidoPremium(context),
      ),
    );
  }

  Widget _contenidoPremium(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(18),
      itemCount: pasos.length,
      itemBuilder: (context, index) {
        final paso = pasos[index];

        return Card(
          margin: const EdgeInsets.only(bottom: 16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  paso.titulo,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                SelectableText(
                  paso.contenido,
                  style: const TextStyle(fontSize: 15),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _bloqueoPremium(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 520),
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: colorScheme.primary.withOpacity(0.25),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.workspace_premium,
                size: 60,
                color: colorScheme.primary,
              ),
              const SizedBox(height: 16),
              const Text(
                'Función Premium',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'El procedimiento completo estará disponible próximamente para usuarios premium.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 20),
              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Incluye:\n'
                  '✓ Desarrollo paso a paso\n'
                  '✓ Fórmulas aplicadas\n'
                  '✓ Sustitución de valores\n'
                  '✓ Polinomio reducido\n'
                  '✓ Evaluaciones completas',
                  style: TextStyle(fontSize: 15),
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.arrow_back),
                  label: const Text('Regresar'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}