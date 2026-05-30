import 'package:flutter/material.dart';
import 'newton_screen.dart';
import 'lagrange_screen.dart';
import 'about_screen.dart';

class HomeScreen extends StatelessWidget {
  final bool modoOscuro;
  final ValueChanged<bool> onCambiarTema;

  const HomeScreen({
    super.key,
    required this.modoOscuro,
    required this.onCambiarTema,
  });

  void _mostrarMensaje(BuildContext context, String metodo) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$metodo estará disponible próximamente.'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Route _crearRuta(Widget pantalla) {
    return PageRouteBuilder(
      pageBuilder: (context, animation, secondaryAnimation) => pantalla,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        final curva = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
        );

        return FadeTransition(
          opacity: curva,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0.08, 0),
              end: Offset.zero,
            ).animate(curva),
            child: child,
          ),
        );
      },
      transitionDuration: const Duration(milliseconds: 350),
    );
  }

  void _irANewton(BuildContext context) {
    Navigator.push(
      context,
      _crearRuta(const NewtonScreen()),
    );
  }

  void _irALagrange(BuildContext context) {
    Navigator.push(
      context,
      _crearRuta(const LagrangeScreen()),
    );
  }

  void _irAAbout(BuildContext context) {
    Navigator.push(
      context,
      _crearRuta(const AboutScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final esMovil = MediaQuery.of(context).size.width < 600;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Métodos Numéricos'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            tooltip: 'Acerca de',
            onPressed: () => _irAAbout(context),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Row(
              children: [
                Icon(modoOscuro ? Icons.dark_mode : Icons.light_mode),
                Switch(
                  value: modoOscuro,
                  onChanged: onCambiarTema,
                ),
              ],
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.all(esMovil ? 18 : 32),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: Container(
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
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircleAvatar(
                      radius: esMovil ? 44 : 50,
                      backgroundColor: colorScheme.primaryContainer,
                      child: Icon(
                        Icons.calculate,
                        size: esMovil ? 50 : 56,
                        color: colorScheme.primary,
                      ),
                    ),
                    const SizedBox(height: 22),

                    Text(
                      'Aplicación de Métodos Numéricos',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: esMovil ? 24 : 30,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),

                    Text(
                      'Herramienta académica para interpolación, evaluación de funciones y análisis gráfico.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: esMovil ? 15 : 17,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 30),

                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Métodos disponibles',
                        style: TextStyle(
                          fontSize: esMovil ? 18 : 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),

                    _botonMetodo(
                      context: context,
                      texto: 'Interpolación de Newton',
                      subtitulo:
                          'Diferencias divididas, polinomio y gráfica',
                      estado: 'Disponible',
                      icono: Icons.timeline,
                      onPressed: () => _irANewton(context),
                    ),
                    const SizedBox(height: 14),

                    _botonMetodo(
                      context: context,
                      texto: 'Interpolación de Lagrange',
                      subtitulo:
                          'Polinomio, evaluación y representación gráfica',
                      estado: 'Disponible',
                      icono: Icons.functions,
                      onPressed: () => _irALagrange(context),
                    ),
                    const SizedBox(height: 24),

                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Próximamente',
                        style: TextStyle(
                          fontSize: esMovil ? 18 : 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),

                    _botonMetodo(
                      context: context,
                      texto: 'Método de Euler',
                      subtitulo:
                          'Resolución numérica de ecuaciones diferenciales',
                      estado: 'Próximamente',
                      icono: Icons.update,
                      onPressed: () =>
                          _mostrarMensaje(context, 'Método de Euler'),
                      deshabilitadoVisual: true,
                    ),

                    const SizedBox(height: 26),
                    Divider(color: colorScheme.outlineVariant),
                    const SizedBox(height: 14),

                    Text(
                      'Proyecto académico · Versión 1.0.0 · 2026',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13,
                        color: colorScheme.onSurfaceVariant,
                      ),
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

  Widget _botonMetodo({
    required BuildContext context,
    required String texto,
    required String subtitulo,
    required String estado,
    required IconData icono,
    required VoidCallback onPressed,
    bool deshabilitadoVisual = false,
  }) {
    final colorScheme = Theme.of(context).colorScheme;

    return SizedBox(
      width: double.infinity,
      child: Card(
        elevation: 0,
        color: deshabilitadoVisual
            ? colorScheme.surfaceContainerHighest
            : colorScheme.primaryContainer.withOpacity(0.75),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(
            color: deshabilitadoVisual
                ? colorScheme.outlineVariant
                : colorScheme.primary.withOpacity(0.18),
          ),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onPressed,
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: deshabilitadoVisual
                      ? colorScheme.surface
                      : colorScheme.primary,
                  child: Icon(
                    icono,
                    color: deshabilitadoVisual
                        ? colorScheme.onSurfaceVariant
                        : colorScheme.onPrimary,
                  ),
                ),
                const SizedBox(width: 16),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        texto,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 5),

                      Text(
                        subtitulo,
                        style: TextStyle(
                          fontSize: 14,
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 8),

                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: deshabilitadoVisual
                              ? colorScheme.surface
                              : colorScheme.primary.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          estado,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: deshabilitadoVisual
                                ? colorScheme.onSurfaceVariant
                                : colorScheme.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                Icon(
                  deshabilitadoVisual
                      ? Icons.lock_clock
                      : Icons.arrow_forward_ios,
                  size: 18,
                  color: colorScheme.onSurfaceVariant,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}