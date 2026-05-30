import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:fl_chart/fl_chart.dart';

import '../logic/lagrange_logic.dart';
import '../services/pdf_service.dart';
import 'procedimiento_screen.dart';
import 'pdf_preview_screen.dart';

class LagrangeScreen extends StatefulWidget {
  const LagrangeScreen({super.key});

  @override
  State<LagrangeScreen> createState() => _LagrangeScreenState();
}

class _LagrangeScreenState extends State<LagrangeScreen> {
  final cantidadController = TextEditingController();
  final inicioController = TextEditingController();
  final finController = TextEditingController();
  final pasoController = TextEditingController();

  final GlobalKey graficaKey = GlobalKey();

  List<TextEditingController> xControllers = [];
  List<TextEditingController> yControllers = [];

  List<double> valoresEvaluacion = [];
  List<double> puntosX = [];
  List<double> puntosY = [];

  LagrangeResultado? resultadoLagrange;

  bool premiumDesbloqueado = true;

  bool get esMovil => MediaQuery.of(context).size.width < 600;

  void generarCampos() {
    final cantidad = int.tryParse(cantidadController.text);

    if (cantidad == null || cantidad < 2) {
      mostrarMensaje('Ingresa una cantidad válida mayor o igual a 2');
      return;
    }

    setState(() {
      for (final c in xControllers) {
        c.dispose();
      }

      for (final c in yControllers) {
        c.dispose();
      }

      xControllers = List.generate(cantidad, (_) => TextEditingController());
      yControllers = List.generate(cantidad, (_) => TextEditingController());

      valoresEvaluacion.clear();
      puntosX.clear();
      puntosY.clear();
      resultadoLagrange = null;
    });
  }

  void generarValoresEvaluacion() {
    final inicio = double.tryParse(inicioController.text.trim());
    final fin = double.tryParse(finController.text.trim());
    final paso = double.tryParse(pasoController.text.trim());

    if (inicio == null || fin == null || paso == null) {
      mostrarMensaje('Completa inicio, fin y paso correctamente');
      return;
    }

    if (paso <= 0) {
      mostrarMensaje('El paso debe ser mayor que 0');
      return;
    }

    if (inicio > fin) {
      mostrarMensaje('El inicio no puede ser mayor que el fin');
      return;
    }

    final cantidadAproximada = ((fin - inicio) / paso).abs();

    if (cantidadAproximada > 500) {
      mostrarMensaje('El rango genera demasiados valores. Usa un paso más grande.');
      return;
    }

    final valores = <double>[];
    double actual = inicio;

    while (actual <= fin + 0.000001) {
      valores.add(double.parse(actual.toStringAsFixed(6)));
      actual += paso;
    }

    setState(() {
      valoresEvaluacion = valores;
      resultadoLagrange = null;
    });
  }

  void calcularLagrange() {
    try {
      if (xControllers.isEmpty || yControllers.isEmpty) {
        mostrarMensaje('Primero genera los campos de puntos');
        return;
      }

      if (valoresEvaluacion.isEmpty) {
        mostrarMensaje('Primero genera los valores a evaluar');
        return;
      }

      final x = <double>[];
      final y = <double>[];

      for (int i = 0; i < xControllers.length; i++) {
        final valorX = double.tryParse(xControllers[i].text.trim());
        final valorY = double.tryParse(yControllers[i].text.trim());

        if (valorX == null) {
          mostrarMensaje('El valor x$i no es válido');
          return;
        }

        if (valorY == null) {
          mostrarMensaje('El valor y$i no es válido');
          return;
        }

        x.add(valorX);
        y.add(valorY);
      }

      if (x.toSet().length != x.length) {
        mostrarMensaje('No se permiten valores repetidos en x');
        return;
      }

      final inicioGrafica = double.tryParse(inicioController.text.trim());
      final finGrafica = double.tryParse(finController.text.trim());
      final pasoGrafica = double.tryParse(pasoController.text.trim());

      final resultado = LagrangeLogic.calcular(
        x: x,
        y: y,
        valoresEvaluacion: valoresEvaluacion,
        inicioGrafica: inicioGrafica,
        finGrafica: finGrafica,
        pasoGrafica: pasoGrafica ?? 0.1,
      );

      setState(() {
        puntosX = x;
        puntosY = y;
        resultadoLagrange = resultado;
      });
    } catch (e) {
      mostrarMensaje('Ocurrió un error al calcular. Revisa los datos.');
    }
  }

  void abrirProcedimiento() {
    if (resultadoLagrange == null) {
      mostrarMensaje('Primero debes calcular el método.');
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ProcedimientoScreen(
          titulo: 'Procedimiento Lagrange',
          pasos: resultadoLagrange!.procedimiento,
          esPremium: premiumDesbloqueado,
        ),
      ),
    );
  }

  Future<Uint8List?> capturarGrafica() async {
    try {
      final boundary =
          graficaKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;

      if (boundary == null) return null;

      final image = await boundary.toImage(pixelRatio: 3.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);

      return byteData?.buffer.asUint8List();
    } catch (e) {
      return null;
    }
  }

  Future<void> descargarPdf() async {
    if (resultadoLagrange == null) {
      mostrarMensaje('Primero debes calcular el método.');
      return;
    }

    if (!premiumDesbloqueado) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ProcedimientoScreen(
            titulo: 'Reporte PDF Premium',
            pasos: resultadoLagrange!.procedimiento,
            esPremium: false,
          ),
        ),
      );
      return;
    }

    mostrarMensaje('Generando vista previa PDF...');

    final imagenGrafica = await capturarGrafica();

    final pdfBytes = await PdfService.generarReporte(
      titulo: 'Reporte de Interpolación de Lagrange',
      puntosX: puntosX,
      puntosY: puntosY,
      polinomioOriginal: resultadoLagrange!.polinomioLagrange,
      polinomioReducido: resultadoLagrange!.polinomioReducido,
      evaluaciones: resultadoLagrange!.evaluaciones,
      procedimiento: resultadoLagrange!.procedimiento,
      imagenGrafica: imagenGrafica,
    );

    if (!mounted) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PdfPreviewScreen(
          titulo: 'Vista previa PDF - Lagrange',
          pdfBytes: pdfBytes,
        ),
      ),
    );
  }

  void limpiarResultados() {
    setState(() {
      valoresEvaluacion.clear();
      puntosX.clear();
      puntosY.clear();
      resultadoLagrange = null;
    });
  }

  void limpiarTodo() {
    setState(() {
      cantidadController.clear();
      inicioController.clear();
      finController.clear();
      pasoController.clear();

      for (final c in xControllers) {
        c.dispose();
      }

      for (final c in yControllers) {
        c.dispose();
      }

      xControllers.clear();
      yControllers.clear();
      valoresEvaluacion.clear();
      puntosX.clear();
      puntosY.clear();
      resultadoLagrange = null;
    });
  }

  void mostrarMensaje(String mensaje) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(mensaje), behavior: SnackBarBehavior.floating),
    );
  }

  String formato(double valor) => valor.toStringAsFixed(2);

  @override
  void dispose() {
    cantidadController.dispose();
    inicioController.dispose();
    finController.dispose();
    pasoController.dispose();

    for (final c in xControllers) {
      c.dispose();
    }

    for (final c in yControllers) {
      c.dispose();
    }

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final padding = esMovil ? 12.0 : 22.0;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      appBar: AppBar(
        title: const Text('Interpolación de Lagrange'),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: limpiarResultados,
            icon: const Icon(Icons.refresh),
            tooltip: 'Limpiar resultados',
          ),
          IconButton(
            onPressed: limpiarTodo,
            icon: const Icon(Icons.cleaning_services),
            tooltip: 'Limpiar todo',
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(padding),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: Container(
                width: double.infinity,
                padding: EdgeInsets.all(esMovil ? 14 : 22),
                decoration: BoxDecoration(
                  color: colorScheme.surface,
                  borderRadius: BorderRadius.circular(22),
                  boxShadow: [
                    BoxShadow(
                      blurRadius: 12,
                      color: Colors.black.withOpacity(0.10),
                      offset: const Offset(0, 4),
                    ),
                  ],
                  border: Border.all(color: colorScheme.primary.withOpacity(0.20)),
                ),
                child: Column(
                  children: [
                    _tarjetaEntrada(),
                    if (resultadoLagrange != null) ...[
                      const SizedBox(height: 24),
                      _tarjetaPolinomio(),
                      const SizedBox(height: 22),
                      _tarjetaEvaluaciones(),
                      const SizedBox(height: 22),
                      _tarjetaGrafica(),
                    ],
                    const SizedBox(height: 20),
                    TextButton.icon(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.arrow_back),
                      label: const Text('Regresar al menú principal'),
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

  Widget _tarjetaBase({
    required String titulo,
    required IconData icono,
    required Widget child,
  }) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(esMovil ? 14 : 18),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest.withOpacity(0.55),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colorScheme.primary.withOpacity(0.20)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icono, color: colorScheme.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  titulo,
                  style: TextStyle(
                    fontSize: esMovil ? 18 : 21,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }

  Widget _campoNumero({
    required TextEditingController controller,
    required String label,
    IconData? icono,
  }) {
    return TextField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(
        decimal: true,
        signed: true,
      ),
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
        prefixIcon: icono == null ? null : Icon(icono),
      ),
    );
  }

  Widget _filaResponsive(List<Widget> children) {
    if (esMovil) {
      return Column(
        children: [
          for (int i = 0; i < children.length; i++) ...[
            children[i],
            if (i < children.length - 1) const SizedBox(height: 12),
          ],
        ],
      );
    }

    return Row(
      children: [
        for (int i = 0; i < children.length; i++) ...[
          Expanded(child: children[i]),
          if (i < children.length - 1) const SizedBox(width: 12),
        ],
      ],
    );
  }

  Widget _botonesResponsive({
    required Widget primero,
    required Widget segundo,
  }) {
    if (esMovil) {
      return Column(
        children: [
          SizedBox(width: double.infinity, height: 52, child: primero),
          const SizedBox(height: 12),
          SizedBox(width: double.infinity, height: 52, child: segundo),
        ],
      );
    }

    return Row(
      children: [
        Expanded(child: SizedBox(height: 52, child: primero)),
        const SizedBox(width: 12),
        Expanded(child: SizedBox(height: 52, child: segundo)),
      ],
    );
  }

  Widget _tarjetaEntrada() {
    final colorScheme = Theme.of(context).colorScheme;

    return _tarjetaBase(
      titulo: 'Datos de entrada',
      icono: Icons.edit_note,
      child: Column(
        children: [
          _campoNumero(
            controller: cantidadController,
            label: 'Cantidad de puntos',
            icono: Icons.format_list_numbered,
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton.icon(
              onPressed: generarCampos,
              icon: const Icon(Icons.add),
              label: const Text('Generar campos'),
            ),
          ),
          const SizedBox(height: 20),
          for (int i = 0; i < xControllers.length; i++) ...[
            _filaResponsive([
              _campoNumero(controller: xControllers[i], label: 'x$i'),
              _campoNumero(controller: yControllers[i], label: 'y$i'),
            ]),
            const SizedBox(height: 12),
          ],
          if (xControllers.isNotEmpty) ...[
            const SizedBox(height: 12),
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Rango de evaluación',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 12),
            _filaResponsive([
              _campoNumero(controller: inicioController, label: 'Inicio'),
              _campoNumero(controller: finController, label: 'Fin'),
              _campoNumero(controller: pasoController, label: 'Paso'),
            ]),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: OutlinedButton.icon(
                onPressed: generarValoresEvaluacion,
                icon: const Icon(Icons.visibility),
                label: const Text('Ver valores a evaluar'),
              ),
            ),
            if (valoresEvaluacion.isNotEmpty) ...[
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: colorScheme.primaryContainer.withOpacity(0.55),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Text(
                    valoresEvaluacion.map((v) => formato(v)).join(', '),
                    style: const TextStyle(fontSize: 15),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              _botonesResponsive(
                primero: ElevatedButton.icon(
                  onPressed: calcularLagrange,
                  icon: const Icon(Icons.calculate),
                  label: const Text('Calcular'),
                ),
                segundo: OutlinedButton.icon(
                  onPressed: limpiarResultados,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Limpiar resultados'),
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }

  Widget _tarjetaPolinomio() {
    return _tarjetaBase(
      titulo: 'Resultado del polinomio',
      icono: Icons.functions,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Polinomio de Lagrange:',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SelectableText(
              resultadoLagrange!.polinomioLagrange,
              style: const TextStyle(fontSize: 16),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Polinomio reducido:',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SelectableText(
              resultadoLagrange!.polinomioReducido,
              style: const TextStyle(fontSize: 16),
            ),
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton.icon(
              onPressed: abrirProcedimiento,
              icon: const Icon(Icons.workspace_premium),
              label: const Text('Ver procedimiento completo ⭐'),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: OutlinedButton.icon(
              onPressed: descargarPdf,
              icon: const Icon(Icons.picture_as_pdf),
              label: const Text('Vista previa / descargar PDF ⭐'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _tarjetaEvaluaciones() {
    final evaluaciones = resultadoLagrange!.evaluaciones;
    final colorScheme = Theme.of(context).colorScheme;

    return _tarjetaBase(
      titulo: 'Evaluación de P(x)',
      icono: Icons.calculate,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          headingRowColor: WidgetStateProperty.all(colorScheme.primaryContainer),
          columns: const [
            DataColumn(label: Text('x')),
            DataColumn(label: Text('P(x)')),
          ],
          rows: evaluaciones.map((fila) {
            return DataRow(
              cells: [
                DataCell(Text(formato(fila['x']!))),
                DataCell(Text(formato(fila['px']!))),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _tarjetaGrafica() {
    final colorScheme = Theme.of(context).colorScheme;
    final puntosGrafica = resultadoLagrange!.puntosGrafica;

    if (puntosGrafica.length < 2) {
      return _tarjetaBase(
        titulo: 'Gráfica del polinomio',
        icono: Icons.show_chart,
        child: const Text('No hay suficientes puntos para graficar.'),
      );
    }

    final curva = puntosGrafica.map((fila) {
      return FlSpot(fila['x']!, fila['px']!);
    }).toList();

    final puntosOriginales = <FlSpot>[];

    for (int i = 0; i < puntosX.length; i++) {
      puntosOriginales.add(FlSpot(puntosX[i], puntosY[i]));
    }

    final todosLosPuntos = [...curva, ...puntosOriginales];

    final minX = todosLosPuntos.map((p) => p.x).reduce((a, b) => a < b ? a : b);
    final maxX = todosLosPuntos.map((p) => p.x).reduce((a, b) => a > b ? a : b);
    final minY = todosLosPuntos.map((p) => p.y).reduce((a, b) => a < b ? a : b);
    final maxY = todosLosPuntos.map((p) => p.y).reduce((a, b) => a > b ? a : b);

    return _tarjetaBase(
      titulo: 'Gráfica del polinomio',
      icono: Icons.show_chart,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: colorScheme.primaryContainer.withOpacity(0.55),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(Icons.show_chart, color: colorScheme.primary),
                  const SizedBox(width: 6),
                  const Text(
                    'Curva del polinomio',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(width: 24),
                  const Icon(Icons.circle, color: Colors.deepOrange, size: 14),
                  const SizedBox(width: 6),
                  const Text(
                    'Puntos originales',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          RepaintBoundary(
            key: graficaKey,
            child: Container(
              color: colorScheme.surface,
              child: SizedBox(
                height: esMovil ? 300 : 380,
                child: LineChart(
                  LineChartData(
                    minX: minX - 1,
                    maxX: maxX + 1,
                    minY: minY == maxY ? minY - 1 : minY - 1,
                    maxY: minY == maxY ? maxY + 1 : maxY + 1,
                    gridData: const FlGridData(show: true),
                    borderData: FlBorderData(show: true),
                    titlesData: const FlTitlesData(
                      topTitles: AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      rightTitles: AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                    ),
                    lineBarsData: [
                      LineChartBarData(
                        spots: curva,
                        isCurved: true,
                        curveSmoothness: 0.2,
                        color: colorScheme.primary,
                        barWidth: 4,
                        belowBarData: BarAreaData(
                          show: true,
                          color: colorScheme.primary.withOpacity(0.10),
                        ),
                        dotData: const FlDotData(show: false),
                      ),
                      LineChartBarData(
                        spots: puntosOriginales,
                        isCurved: false,
                        color: Colors.deepOrange,
                        barWidth: 0,
                        dotData: FlDotData(
                          show: true,
                          getDotPainter: (spot, percent, bar, index) {
                            return FlDotCirclePainter(
                              radius: esMovil ? 5 : 6,
                              color: Colors.deepOrange,
                              strokeWidth: 2,
                              strokeColor: colorScheme.surface,
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}