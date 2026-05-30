import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../logic/procedimiento_paso.dart';

class PdfService {
  static Future<Uint8List> generarReporte({
    required String titulo,
    required List<double> puntosX,
    required List<double> puntosY,
    required String polinomioOriginal,
    required String polinomioReducido,
    required List<Map<String, double>> evaluaciones,
    required List<ProcedimientoPaso> procedimiento,
    List<List<double?>>? tablaNewton,
    Uint8List? imagenGrafica,
  }) async {
    final pdf = pw.Document();
    final fecha = DateTime.now();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(28),
        build: (context) {
          return [
            _encabezado(titulo, fecha),
            pw.SizedBox(height: 18),
            _seccionTitulo('1. Datos ingresados'),
            _tablaPuntos(puntosX, puntosY),
            pw.SizedBox(height: 16),
            _seccionTitulo('2. Polinomio original'),
            _cajaTexto(polinomioOriginal),
            pw.SizedBox(height: 16),
            _seccionTitulo('3. Polinomio reducido'),
            _cajaTexto(polinomioReducido),
            if (tablaNewton != null) ...[
              pw.SizedBox(height: 16),
              _seccionTitulo('4. Tabla de diferencias divididas'),
              _tablaNewton(tablaNewton),
            ],
            pw.SizedBox(height: 16),
            _seccionTitulo(
              tablaNewton != null ? '5. Evaluaciones' : '4. Evaluaciones',
            ),
            _tablaEvaluaciones(evaluaciones),
            if (imagenGrafica != null) ...[
              pw.SizedBox(height: 16),
              _seccionTitulo(
                tablaNewton != null
                    ? '6. Gráfica del polinomio'
                    : '5. Gráfica del polinomio',
              ),
              pw.SizedBox(height: 10),
              pw.Center(
                child: pw.Image(
                  pw.MemoryImage(imagenGrafica),
                  height: 250,
                  fit: pw.BoxFit.contain,
                ),
              ),
            ],
            pw.SizedBox(height: 16),
            _seccionTitulo(_tituloProcedimiento(tablaNewton, imagenGrafica)),
            ...procedimiento.map(_tarjetaPaso),
          ];
        },
      ),
    );

    return pdf.save();
  }

  static pw.Widget _encabezado(String titulo, DateTime fecha) {
    return pw.Container(
      width: double.infinity,
      padding: const pw.EdgeInsets.all(14),
      decoration: pw.BoxDecoration(
        color: PdfColors.blueGrey900,
        borderRadius: pw.BorderRadius.circular(10),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            titulo,
            style: pw.TextStyle(
              fontSize: 21,
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.white,
            ),
          ),
          pw.SizedBox(height: 6),
          pw.Text(
            'Métodos Numéricos - Reporte generado automáticamente',
            style: const pw.TextStyle(fontSize: 11, color: PdfColors.white),
          ),
          pw.SizedBox(height: 4),
          pw.Text(
            'Fecha: ${_formatoFecha(fecha)}',
            style: const pw.TextStyle(fontSize: 10, color: PdfColors.white),
          ),
        ],
      ),
    );
  }

  static pw.Widget _seccionTitulo(String texto) {
    return pw.Text(
      texto,
      style: pw.TextStyle(
        fontSize: 15,
        fontWeight: pw.FontWeight.bold,
        color: PdfColors.blueGrey900,
      ),
    );
  }

  static pw.Widget _texto(String texto) {
    return pw.Text(texto, style: const pw.TextStyle(fontSize: 10.5));
  }

  static pw.Widget _cajaTexto(String texto) {
    return pw.Container(
      width: double.infinity,
      padding: const pw.EdgeInsets.all(10),
      decoration: pw.BoxDecoration(
        color: PdfColors.grey100,
        border: pw.Border.all(color: PdfColors.grey400),
        borderRadius: pw.BorderRadius.circular(8),
      ),
      child: _texto(texto),
    );
  }

  static pw.Widget _tablaPuntos(List<double> x, List<double> y) {
    return pw.Table.fromTextArray(
      headers: ['Punto', 'x', 'y'],
      data: List.generate(
        x.length,
        (i) => ['P$i', _formato(x[i]), _formato(y[i])],
      ),
      headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
      cellStyle: const pw.TextStyle(fontSize: 10),
      cellAlignment: pw.Alignment.center,
      headerDecoration: const pw.BoxDecoration(color: PdfColors.grey300),
    );
  }

  static pw.Widget _tablaEvaluaciones(List<Map<String, double>> evaluaciones) {
    return pw.Table.fromTextArray(
      headers: ['x', 'P(x)'],
      data: evaluaciones.map((fila) {
        return [
          _formato(fila['x'] ?? 0),
          _formato(fila['px'] ?? 0),
        ];
      }).toList(),
      headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
      cellStyle: const pw.TextStyle(fontSize: 10),
      cellAlignment: pw.Alignment.center,
      headerDecoration: const pw.BoxDecoration(color: PdfColors.grey300),
    );
  }

  static pw.Widget _tablaNewton(List<List<double?>> tabla) {
    final headers = <String>[
      'x',
      'f[x]',
      for (int i = 1; i < tabla.length; i++) 'Orden $i',
    ];

    final data = tabla.map((fila) {
      return fila.map((valor) {
        if (valor == null) return '';
        return _formato(valor);
      }).toList();
    }).toList();

    return pw.Table.fromTextArray(
      headers: headers,
      data: data,
      headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
      cellStyle: const pw.TextStyle(fontSize: 8.5),
      cellAlignment: pw.Alignment.center,
      headerDecoration: const pw.BoxDecoration(color: PdfColors.grey300),
    );
  }

  static pw.Widget _tarjetaPaso(ProcedimientoPaso paso) {
    return pw.Container(
      margin: const pw.EdgeInsets.only(bottom: 12),
      padding: const pw.EdgeInsets.all(10),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey400),
        borderRadius: pw.BorderRadius.circular(8),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            paso.titulo,
            style: pw.TextStyle(
              fontSize: 12.5,
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.blueGrey800,
            ),
          ),
          pw.SizedBox(height: 6),
          _texto(paso.contenido),
        ],
      ),
    );
  }

  static String _tituloProcedimiento(
    List<List<double?>>? tablaNewton,
    Uint8List? imagenGrafica,
  ) {
    if (tablaNewton != null && imagenGrafica != null) {
      return '7. Procedimiento completo';
    }

    if (tablaNewton != null) {
      return '6. Procedimiento completo';
    }

    if (imagenGrafica != null) {
      return '6. Procedimiento completo';
    }

    return '5. Procedimiento completo';
  }

  static String _formato(double valor) {
    return valor.toStringAsFixed(2);
  }

  static String _formatoFecha(DateTime fecha) {
    final dia = fecha.day.toString().padLeft(2, '0');
    final mes = fecha.month.toString().padLeft(2, '0');
    final anio = fecha.year.toString();
    final hora = fecha.hour.toString().padLeft(2, '0');
    final minuto = fecha.minute.toString().padLeft(2, '0');

    return '$dia/$mes/$anio $hora:$minuto';
  }
}