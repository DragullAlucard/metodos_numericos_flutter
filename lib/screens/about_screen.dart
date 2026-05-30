import 'package:flutter/material.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final esMovil = MediaQuery.of(context).size.width < 600;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Acerca de'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.all(esMovil ? 18 : 32),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: Container(
                width: double.infinity,
                padding: EdgeInsets.all(esMovil ? 22 : 32),
                decoration: BoxDecoration(
                  color: colorScheme.surface,
                  borderRadius: BorderRadius.circular(28),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.10),
                      blurRadius: 18,
                      offset: const Offset(0, 8),
                    ),
                  ],
                  border: Border.all(
                    color: colorScheme.primary.withOpacity(0.20),
                  ),
                ),
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: esMovil ? 46 : 54,
                      backgroundColor: colorScheme.primaryContainer,
                      child: Icon(
                        Icons.calculate,
                        size: esMovil ? 52 : 60,
                        color: colorScheme.primary,
                      ),
                    ),
                    const SizedBox(height: 22),
                    Text(
                      'Interpolación Lagrange-Newton',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: esMovil ? 24 : 30,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Versión 1.0',
                      style: TextStyle(
                        fontSize: 15,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 24),
                    _infoCard(
                      context,
                      icono: Icons.school,
                      titulo: 'Proyecto académico',
                      contenido: 'Proyecto Final Métodos Numéricos',
                    ),
                    const SizedBox(height: 12),
                    _infoCard(
                      context,
                      icono: Icons.computer,
                      titulo: 'Carrera',
                      contenido: 'Ingeniería de Sistemas',
                    ),
                    const SizedBox(height: 12),
                    _infoCard(
                      context,
                      icono: Icons.account_balance,
                      titulo: 'Universidad',
                      contenido: 'Universidad Mariano Gálvez de Guatemala',
                    ),
                    const SizedBox(height: 12),
                    _infoCard(
                      context,
                      icono: Icons.calendar_month,
                      titulo: 'Año',
                      contenido: '@2026',
                    ),
                    const SizedBox(height: 12),
                    _infoCard(
                      context,
                      icono: Icons.build,
                      titulo: 'Herramientas usadas',
                      contenido: 'Flutter · Dart · fl_chart',
                    ),
                    const SizedBox(height: 12),
                    _infoCard(
                      context,
                      icono: Icons.person,
                      titulo: 'Developed by',
                      contenido: '@AKDav',
                    ),
                    const SizedBox(height: 24),
                    TextButton.icon(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.arrow_back),
                      label: const Text('Regresar'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _infoCard(
    BuildContext context, {
    required IconData icono,
    required String titulo,
    required String contenido,
  }) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest.withOpacity(0.55),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: colorScheme.primary.withOpacity(0.15),
        ),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: colorScheme.primaryContainer,
            child: Icon(
              icono,
              color: colorScheme.primary,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  titulo,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  contenido,
                  style: TextStyle(
                    fontSize: 15,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}