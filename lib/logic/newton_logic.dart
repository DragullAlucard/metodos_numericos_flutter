import 'procedimiento_paso.dart';

class NewtonResultado {
  final List<List<double?>> tabla;
  final String polinomioNewton;
  final String polinomioReducido;
  final List<Map<String, double>> evaluaciones;
  final List<Map<String, double>> puntosGrafica;
  final List<ProcedimientoPaso> procedimiento;

  NewtonResultado({
    required this.tabla,
    required this.polinomioNewton,
    required this.polinomioReducido,
    required this.evaluaciones,
    required this.puntosGrafica,
    required this.procedimiento,
  });
}

class NewtonLogic {
  static NewtonResultado calcular({
    required List<double> x,
    required List<double> y,
    required List<double> valoresEvaluacion,
    double? inicioGrafica,
    double? finGrafica,
    double pasoGrafica = 0.1,
  }) {
    final int n = x.length;

    if (x.length != y.length) {
      throw Exception('La cantidad de valores X y Y debe ser igual.');
    }

    if (n < 2) {
      throw Exception('Debe ingresar al menos 2 puntos.');
    }

    if (x.toSet().length != x.length) {
      throw Exception('No se permiten valores repetidos en X.');
    }

    final tabla = List.generate(
      n,
      (_) => List<double?>.filled(n + 1, null),
    );

    for (int i = 0; i < n; i++) {
      tabla[i][0] = x[i];
      tabla[i][1] = y[i];
    }

    final pasosDiferencias = <String>[];

    for (int col = 2; col <= n; col++) {
      for (int fila = 0; fila <= n - col; fila++) {
        final numerador = tabla[fila + 1][col - 1]! - tabla[fila][col - 1]!;
        final denominador = x[fila + col - 1] - x[fila];
        final resultado = numerador / denominador;

        tabla[fila][col] = resultado;

        pasosDiferencias.add(
          'f[${_formato(x[fila])}, ${_formato(x[fila + col - 1])}] = '
          '(${_formato(tabla[fila + 1][col - 1]!)} - ${_formato(tabla[fila][col - 1]!)}) / '
          '(${_formato(x[fila + col - 1])} - ${_formato(x[fila])}) = '
          '${_formato(resultado)}',
        );
      }
    }

    final coeficientesNewton = <double>[];

    for (int i = 1; i <= n; i++) {
      coeficientesNewton.add(tabla[0][i]!);
    }

    final polinomioNewton = _generarPolinomioNewton(coeficientesNewton, x);

    final coeficientesReducidos = _reducirPolinomio(coeficientesNewton, x);
    final polinomioReducido = _generarPolinomioReducido(coeficientesReducidos);

    final evaluaciones = valoresEvaluacion.map((valor) {
      return {
        'x': _redondear(valor),
        'px': _redondear(_evaluarNewton(valor, coeficientesNewton, x)),
      };
    }).toList();

    final inicio = inicioGrafica ?? x.reduce((a, b) => a < b ? a : b);
    final fin = finGrafica ?? x.reduce((a, b) => a > b ? a : b);

    final puntosGrafica = <Map<String, double>>[];

    for (double valor = inicio; valor <= fin; valor += pasoGrafica) {
      puntosGrafica.add({
        'x': _redondear(valor),
        'px': _redondear(_evaluarNewton(valor, coeficientesNewton, x)),
      });
    }

    final procedimiento = _generarProcedimiento(
      x: x,
      y: y,
      tabla: tabla,
      pasosDiferencias: pasosDiferencias,
      coeficientesNewton: coeficientesNewton,
      polinomioNewton: polinomioNewton,
      polinomioReducido: polinomioReducido,
      evaluaciones: evaluaciones,
    );

    return NewtonResultado(
      tabla: tabla,
      polinomioNewton: polinomioNewton,
      polinomioReducido: polinomioReducido,
      evaluaciones: evaluaciones,
      puntosGrafica: puntosGrafica,
      procedimiento: procedimiento,
    );
  }

  static List<ProcedimientoPaso> _generarProcedimiento({
    required List<double> x,
    required List<double> y,
    required List<List<double?>> tabla,
    required List<String> pasosDiferencias,
    required List<double> coeficientesNewton,
    required String polinomioNewton,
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
        titulo: '2. Fórmula general de Newton',
        contenido:
            'P(x) = a₀ + a₁(x - x₀) + a₂(x - x₀)(x - x₁) + ... + aₙ(x - x₀)(x - x₁)...(x - xₙ₋₁)\n\n'
            'Donde los coeficientes a₀, a₁, a₂, ... se obtienen de la tabla de diferencias divididas.',
      ),
    );

    pasos.add(
      ProcedimientoPaso(
        titulo: '3. Tabla de diferencias divididas',
        contenido: _generarTablaDiferencias(tabla),
      ),
    );

    pasos.add(
      ProcedimientoPaso(
        titulo: '4. Desarrollo de diferencias divididas',
        contenido: pasosDiferencias.join('\n'),
      ),
    );

    pasos.add(
      ProcedimientoPaso(
        titulo: '5. Coeficientes de Newton',
        contenido: _generarCoeficientes(coeficientesNewton),
      ),
    );

    pasos.add(
      ProcedimientoPaso(
        titulo: '6. Polinomio de Newton',
        contenido: polinomioNewton,
      ),
    );

    pasos.add(
      ProcedimientoPaso(
        titulo: '7. Polinomio reducido',
        contenido: polinomioReducido,
      ),
    );

    if (evaluaciones.isNotEmpty) {
      pasos.add(
        ProcedimientoPaso(
          titulo: '8. Evaluaciones realizadas',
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

  static String _generarTablaDiferencias(List<List<double?>> tabla) {
    final buffer = StringBuffer();

    for (int i = 0; i < tabla.length; i++) {
      buffer.write('Fila ${i + 1}: ');

      for (int j = 0; j < tabla[i].length; j++) {
        final valor = tabla[i][j];

        if (valor != null) {
          buffer.write('${_formato(valor)}   ');
        } else {
          buffer.write('-   ');
        }
      }

      buffer.writeln();
    }

    return buffer.toString();
  }

  static String _generarCoeficientes(List<double> coeficientes) {
    final buffer = StringBuffer();

    for (int i = 0; i < coeficientes.length; i++) {
      buffer.writeln('a$i = ${_formato(coeficientes[i])}');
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

  static double _evaluarNewton(
    double valor,
    List<double> coeficientes,
    List<double> x,
  ) {
    double resultado = coeficientes[0];

    for (int i = 1; i < coeficientes.length; i++) {
      double termino = coeficientes[i];

      for (int j = 0; j < i; j++) {
        termino *= (valor - x[j]);
      }

      resultado += termino;
    }

    return resultado;
  }

  static List<double> _reducirPolinomio(
    List<double> coeficientesNewton,
    List<double> x,
  ) {
    List<double> resultado = [coeficientesNewton[0]];

    for (int i = 1; i < coeficientesNewton.length; i++) {
      List<double> termino = [1.0];

      for (int j = 0; j < i; j++) {
        termino = _multiplicarPolinomios(termino, [-x[j], 1.0]);
      }

      termino = termino.map((v) => v * coeficientesNewton[i]).toList();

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
      final double valorA = i < a.length ? a[i] : 0.0;
      final double valorB = i < b.length ? b[i] : 0.0;

      resultado[i] = valorA + valorB;
    }

    return resultado;
  }

  static String _generarPolinomioNewton(
    List<double> coeficientes,
    List<double> x,
  ) {
    String polinomio = 'P(x) = ${_formato(coeficientes[0])}';

    for (int i = 1; i < coeficientes.length; i++) {
      final coef = coeficientes[i];

      if (coef.abs() < 0.000001) continue;

      polinomio += coef >= 0
          ? ' + ${_formato(coef)}'
          : ' - ${_formato(coef.abs())}';

      for (int j = 0; j < i; j++) {
        polinomio += x[j] >= 0
            ? '(x - ${_formato(x[j])})'
            : '(x + ${_formato(x[j].abs())})';
      }
    }

    return polinomio;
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

  static String _formato(double valor) {
    if (valor.abs() < 0.000001) return '0.00';
    return valor.toStringAsFixed(2);
  }

  static double _redondear(double valor) {
    return double.parse(valor.toStringAsFixed(2));
  }
}