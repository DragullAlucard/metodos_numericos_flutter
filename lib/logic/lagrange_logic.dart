import 'procedimiento_paso.dart';

class LagrangeResultado {
  final String polinomioLagrange;
  final String polinomioReducido;
  final List<Map<String, double>> evaluaciones;
  final List<Map<String, double>> puntosGrafica;
  final List<ProcedimientoPaso> procedimiento;

  LagrangeResultado({
    required this.polinomioLagrange,
    required this.polinomioReducido,
    required this.evaluaciones,
    required this.puntosGrafica,
    required this.procedimiento,
  });
}

class LagrangeLogic {
  static LagrangeResultado calcular({
    required List<double> x,
    required List<double> y,
    required List<double> valoresEvaluacion,
    double? inicioGrafica,
    double? finGrafica,
    double pasoGrafica = 0.1,
  }) {
    if (x.length != y.length) {
      throw Exception('La cantidad de valores X y Y debe ser igual.');
    }

    if (x.length < 2) {
      throw Exception('Debe ingresar al menos 2 puntos.');
    }

    if (x.toSet().length != x.length) {
      throw Exception('No se permiten valores repetidos en X.');
    }

    final polinomioLagrange = _generarPolinomioLagrange(x, y);

    final coeficientesReducidos = _reducirPolinomio(x, y);
    final polinomioReducido = _generarPolinomioReducido(coeficientesReducidos);

    final evaluaciones = valoresEvaluacion.map((valor) {
      return {
        'x': _redondear(valor),
        'px': _redondear(_evaluarLagrange(valor, x, y)),
      };
    }).toList();

    final inicio = inicioGrafica ?? x.reduce((a, b) => a < b ? a : b);
    final fin = finGrafica ?? x.reduce((a, b) => a > b ? a : b);

    final puntosGrafica = <Map<String, double>>[];

    for (double valor = inicio; valor <= fin; valor += pasoGrafica) {
      puntosGrafica.add({
        'x': _redondear(valor),
        'px': _redondear(_evaluarLagrange(valor, x, y)),
      });
    }

    final procedimiento = _generarProcedimiento(
      x: x,
      y: y,
      polinomioLagrange: polinomioLagrange,
      polinomioReducido: polinomioReducido,
      evaluaciones: evaluaciones,
    );

    return LagrangeResultado(
      polinomioLagrange: polinomioLagrange,
      polinomioReducido: polinomioReducido,
      evaluaciones: evaluaciones,
      puntosGrafica: puntosGrafica,
      procedimiento: procedimiento,
    );
  }

  static List<ProcedimientoPaso> _generarProcedimiento({
    required List<double> x,
    required List<double> y,
    required String polinomioLagrange,
    required String polinomioReducido,
    required List<Map<String, double>> evaluaciones,
  }) {
    final pasos = <ProcedimientoPaso>[];

    pasos.add(
      ProcedimientoPaso(
        titulo: '1. Datos ingresados',
        contenido: _generarTablaDatos(x, y),
      ),
    );

    pasos.add(
      ProcedimientoPaso(
        titulo: '2. Fórmula general de Lagrange',
        contenido:
            'P(x) = y₀L₀(x) + y₁L₁(x) + y₂L₂(x) + ... + yₙLₙ(x)\n\n'
            'Donde:\n'
            'Lᵢ(x) = Π [(x - xⱼ) / (xᵢ - xⱼ)], con j ≠ i',
      ),
    );

    for (int i = 0; i < x.length; i++) {
      pasos.add(
        ProcedimientoPaso(
          titulo: '3.${i + 1} Construcción de L$i(x)',
          contenido: _generarLi(x, i),
        ),
      );
    }

    pasos.add(
      ProcedimientoPaso(
        titulo: '4. Sustitución en el polinomio',
        contenido: polinomioLagrange,
      ),
    );

    pasos.add(
      ProcedimientoPaso(
        titulo: '5. Polinomio reducido',
        contenido: polinomioReducido,
      ),
    );

    if (evaluaciones.isNotEmpty) {
      pasos.add(
        ProcedimientoPaso(
          titulo: '6. Evaluaciones realizadas',
          contenido: _generarEvaluaciones(evaluaciones),
        ),
      );
    }

    return pasos;
  }

  static String _generarTablaDatos(List<double> x, List<double> y) {
    final buffer = StringBuffer();

    for (int i = 0; i < x.length; i++) {
      buffer.writeln('P$i = (${_formato(x[i])}, ${_formato(y[i])})');
    }

    return buffer.toString();
  }

  static String _generarLi(List<double> x, int i) {
    final buffer = StringBuffer();

    buffer.write('L$i(x) = ');

    for (int j = 0; j < x.length; j++) {
      if (i != j) {
        final denominador = x[i] - x[j];

        if (x[j] >= 0) {
          buffer.write('[(x - ${_formato(x[j])}) / ${_formato(denominador)}]');
        } else {
          buffer.write('[(x + ${_formato(x[j].abs())}) / ${_formato(denominador)}]');
        }
      }
    }

    return buffer.toString();
  }

  static String _generarEvaluaciones(List<Map<String, double>> evaluaciones) {
    final buffer = StringBuffer();

    for (final item in evaluaciones) {
      buffer.writeln(
        'P(${_formato(item['x']!)}) = ${_formato(item['px']!)}',
      );
    }

    return buffer.toString();
  }

  static double _evaluarLagrange(
    double valor,
    List<double> x,
    List<double> y,
  ) {
    double resultado = 0.0;

    for (int i = 0; i < x.length; i++) {
      double termino = y[i];

      for (int j = 0; j < x.length; j++) {
        if (i != j) {
          termino *= (valor - x[j]) / (x[i] - x[j]);
        }
      }

      resultado += termino;
    }

    return resultado;
  }

  static String _generarPolinomioLagrange(List<double> x, List<double> y) {
    String polinomio = 'P(x) = ';

    for (int i = 0; i < x.length; i++) {
      if (i > 0) {
        polinomio += y[i] >= 0 ? ' + ' : ' - ';
      } else if (y[i] < 0) {
        polinomio += '-';
      }

      polinomio += _formato(y[i].abs());

      for (int j = 0; j < x.length; j++) {
        if (i != j) {
          final denominador = x[i] - x[j];

          if (x[j] >= 0) {
            polinomio += '[(x - ${_formato(x[j])}) / ${_formato(denominador)}]';
          } else {
            polinomio += '[(x + ${_formato(x[j].abs())}) / ${_formato(denominador)}]';
          }
        }
      }
    }

    return polinomio;
  }

  static List<double> _reducirPolinomio(List<double> x, List<double> y) {
    List<double> resultado = [0.0];

    for (int i = 0; i < x.length; i++) {
      List<double> termino = [1.0];
      double denominador = 1.0;

      for (int j = 0; j < x.length; j++) {
        if (i != j) {
          termino = _multiplicarPolinomios(termino, [-x[j], 1.0]);
          denominador *= x[i] - x[j];
        }
      }

      final factor = y[i] / denominador;
      termino = termino.map((v) => v * factor).toList();

      resultado = _sumarPolinomios(resultado, termino);
    }

    return resultado;
  }

  static List<double> _multiplicarPolinomios(
    List<double> a,
    List<double> b,
  ) {
    final resultado = List<double>.filled(a.length + b.length - 1, 0.0);

    for (int i = 0; i < a.length; i++) {
      for (int j = 0; j < b.length; j++) {
        resultado[i + j] += a[i] * b[j];
      }
    }

    return resultado;
  }

  static List<double> _sumarPolinomios(
    List<double> a,
    List<double> b,
  ) {
    final maxLength = a.length > b.length ? a.length : b.length;
    final resultado = List<double>.filled(maxLength, 0.0);

    for (int i = 0; i < maxLength; i++) {
      final valorA = i < a.length ? a[i] : 0.0;
      final valorB = i < b.length ? b[i] : 0.0;

      resultado[i] = valorA + valorB;
    }

    return resultado;
  }

  static String _generarPolinomioReducido(List<double> coeficientes) {
    String polinomio = 'P(x) = ';
    bool primerTermino = true;

    for (int i = coeficientes.length - 1; i >= 0; i--) {
      final coef = coeficientes[i];

      if (coef.abs() < 0.000001) continue;

      final positivo = coef >= 0;
      final valorAbs = coef.abs();

      if (primerTermino) {
        if (!positivo) polinomio += '-';
      } else {
        polinomio += positivo ? ' + ' : ' - ';
      }

      if (i == 0) {
        polinomio += _formato(valorAbs);
      } else {
        if ((valorAbs - 1).abs() > 0.000001) {
          polinomio += _formato(valorAbs);
        }

        polinomio += 'x';

        if (i > 1) {
          polinomio += _superIndice(i);
        }
      }

      primerTermino = false;
    }

    if (primerTermino) {
      polinomio += '0.00';
    }

    return polinomio;
  }

  static String _superIndice(int numero) {
    const superIndices = {
      '0': '⁰',
      '1': '¹',
      '2': '²',
      '3': '³',
      '4': '⁴',
      '5': '⁵',
      '6': '⁶',
      '7': '⁷',
      '8': '⁸',
      '9': '⁹',
    };

    return numero
        .toString()
        .split('')
        .map((digito) => superIndices[digito] ?? digito)
        .join();
  }

  static String formato(double valor) {
    return _formato(valor);
  }

  static String _formato(double valor) {
    if (valor.abs() < 0.000001) return '0.00';
    return valor.toStringAsFixed(2);
  }

  static double _redondear(double valor) {
    return double.parse(valor.toStringAsFixed(2));
  }
}