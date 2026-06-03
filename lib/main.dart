import 'dart:math' show log, pow;
import 'package:flutter/material.dart';

void main() {
  runApp(const QuadraticGraphApp());
}

class QuadraticGraphApp extends StatelessWidget {
  const QuadraticGraphApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Kvadrat Funksiya Grafigi',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.indigo,
          brightness: Brightness.light,
        ),
        fontFamily: 'Roboto', // Standart, toza shrift
      ),
      home: const GraphScreen(),
    );
  }
}

class GraphScreen extends StatefulWidget {
  const GraphScreen({super.key});

  @override
  State<GraphScreen> createState() => _GraphScreenState();
}

class _GraphScreenState extends State<GraphScreen> {
  final TextEditingController _controllerA = TextEditingController(text: '1');
  final TextEditingController _controllerB = TextEditingController(text: '0');
  final TextEditingController _controllerC = TextEditingController(text: '0');

  double a = 1.0;
  double b = 0.0;
  double c = 0.0;
  double _scale = 30.0; // 1 birlik = 30 piksel (default). 0.2 -> ±1000, 100 -> ±2
  bool _isGraphVisible = false;

  void _drawGraph() {
    final parsedA = double.tryParse(_controllerA.text.replaceAll(',', '.'));
    final parsedB = double.tryParse(_controllerB.text.replaceAll(',', '.'));
    final parsedC = double.tryParse(_controllerC.text.replaceAll(',', '.'));

    if (parsedA == null || parsedB == null || parsedC == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Iltimos, barcha maydonlarga to\'g\'ri son kiriting.'),
          backgroundColor: Colors.redAccent,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    if (parsedA == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('a ≠ 0 bo\'lishi kerak! Kvadrat funksiya uchun a noldan farqli bo\'lishi shart.'),
          backgroundColor: Colors.orange,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    setState(() {
      a = parsedA;
      b = parsedB;
      c = parsedC;
      _isGraphVisible = true;
    });
  }

  @override
  void dispose() {
    _controllerA.dispose();
    _controllerB.dispose();
    _controllerC.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: const Text(
          'Kvadrat Funksiya',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Kiritish maydonlari kartasi
            Card(
              elevation: 1,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: Colors.grey.shade200),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Funksiya parametrlari',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildInputField('a =', _controllerA),
                    const SizedBox(height: 12),
                    _buildInputField('b =', _controllerB),
                    const SizedBox(height: 12),
                    _buildInputField('c =', _controllerC),
                    const SizedBox(height: 16),
                    // Dinamik funksiya tenglamasi
                    if (_isGraphVisible)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.2)),
                        ),
                        child: Text(
                          _formatEquation(a, b, c),
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: Theme.of(context).colorScheme.primary,
                            fontFamily: 'monospace',
                          ),
                        ),
                      ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        onPressed: _drawGraph,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Theme.of(context).colorScheme.primary,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          elevation: 0,
                        ),
                        child: const Text(
                          'Grafikni chizish',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Grafik chizish maydoni
            if (_isGraphVisible)
              LayoutBuilder(
                builder: (context, constraints) {
                  final graphWidth = constraints.maxWidth;
                  final graphHeight = 400.0;
                  return Card(
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Container(
                      height: graphHeight,
                      padding: const EdgeInsets.all(8),
                      child: Column(
                        children: [
                          // Masshtab boshqaruvi - slayder va zoom tugmalari
                          Padding(
                            padding: const EdgeInsets.only(bottom: 4),
                            child: Row(
                              children: [
                                GestureDetector(
                                  onTap: () => setState(() => _scale = (_scale / 1.3).clamp(0.2, 100.0)),
                                  child: Container(
                                    padding: const EdgeInsets.all(4),
                                    child: Icon(Icons.zoom_out, size: 22, color: Colors.grey.shade600),
                                  ),
                                ),
                                Expanded(
                                  child: Slider(
                                    value: (log(_scale) - log(0.2)) / (log(100) - log(0.2)),
                                    min: 0.0,
                                    max: 1.0,
                                    label: '${_scale.toStringAsFixed(1)} px/birlik',
                                    activeColor: Theme.of(context).colorScheme.primary,
                                    onChanged: (value) {
                                      // Logarifmik masshtab: 0.2 dan 100 gacha
                                      setState(() => _scale = (0.2 * pow(100 / 0.2, value).toDouble()).clamp(0.2, 100.0));
                                    },
                                  ),
                                ),
                                GestureDetector(
                                  onTap: () => setState(() => _scale = (_scale * 1.3).clamp(0.2, 100.0)),
                                  child: Container(
                                    padding: const EdgeInsets.all(4),
                                    child: Icon(Icons.zoom_in, size: 22, color: Colors.grey.shade600),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Expanded(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: GestureDetector(
                                onScaleUpdate: (details) {
                                  final newScale = _scale * details.scale;
                                  setState(() => _scale = newScale.clamp(0.2, 100.0));
                                },
                                child: CustomPaint(
                                  size: Size.infinite,
                                  painter: GraphPainter(
                                    a: a,
                                    b: b,
                                    c: c,
                                    scale: _scale,
                                    primaryColor: Theme.of(context).colorScheme.primary,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          // Masshtab qiymati matni
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              'Masshtab: ${_scale.toStringAsFixed(2)} px = 1 birlik  (X: ${(-graphWidth / 2 / _scale).toStringAsFixed(1)} … ${(graphWidth / 2 / _scale).toStringAsFixed(1)},  Y: ${(-graphHeight / 2 / _scale).toStringAsFixed(1)} … ${(graphHeight / 2 / _scale).toStringAsFixed(1)})',
                              style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildInputField(String label, TextEditingController controller) {
    return Row(
      children: [
        SizedBox(
          width: 32,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.grey.shade800,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: TextFormField(
            controller: controller,
            keyboardType: TextInputType.numberWithOptions(signed: true, decimal: true),
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            decoration: InputDecoration(
              filled: true,
              fillColor: Colors.grey.shade100,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: Theme.of(context).colorScheme.primary, width: 1.5),
              ),
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
            ),
          ),
        ),
      ],
    );
  }

  String _formatEquation(double a, double b, double c) {
    String result = 'y = ';

    // a term
    if (a == 1) {
      result += 'x²';
    } else if (a == -1) {
      result += '-x²';
    } else if (a != 0) {
      result += '${a.toStringAsFixed(2).replaceAll(RegExp(r'\.?0+$'), '')}x²';
    }

    // b term
    if (b > 0) {
      if (b == 1) {
        result += ' + x';
      } else {
        result += ' + ${b.toStringAsFixed(2).replaceAll(RegExp(r'\.?0+$'), '')}x';
      }
    } else if (b < 0) {
      if (b == -1) {
        result += ' - x';
      } else {
        result += ' - ${(-b).toStringAsFixed(2).replaceAll(RegExp(r'\.?0+$'), '')}x';
      }
    }

    // c term
    if (c > 0) {
      result += ' + ${c.toStringAsFixed(2).replaceAll(RegExp(r'\.?0+$'), '')}';
    } else if (c < 0) {
      result += ' - ${(-c).toStringAsFixed(2).replaceAll(RegExp(r'\.?0+$'), '')}';
    }

    return result;
  }
}

// Grafikni chizish uchun maxsus painter klassi
class GraphPainter extends CustomPainter {
  final double a, b, c;
  final double scale;
  final Color primaryColor;

  GraphPainter({required this.a, required this.b, required this.c, required this.scale, required this.primaryColor});

  @override
  void paint(Canvas canvas, Size size) {
    final centerX = size.width / 2;
    final centerY = size.height / 2;

    // 1. Orqa fon va katakchalar (Grid)
    final gridPaint = Paint()
      ..color = Colors.grey.shade300
      ..strokeWidth = 1.0;

    // Vertikal katakchalar
    for (double i = centerX; i < size.width; i += scale) {
      canvas.drawLine(Offset(i, 0), Offset(i, size.height), gridPaint);
    }
    for (double i = centerX; i > 0; i -= scale) {
      canvas.drawLine(Offset(i, 0), Offset(i, size.height), gridPaint);
    }

    // Gorizontal katakchalar
    for (double i = centerY; i < size.height; i += scale) {
      canvas.drawLine(Offset(0, i), Offset(size.width, i), gridPaint);
    }
    for (double i = centerY; i > 0; i -= scale) {
      canvas.drawLine(Offset(0, i), Offset(size.width, i), gridPaint);
    }

    // 2. Asosiy o'qlar (X va Y)
    final axisPaint = Paint()
      ..color = Colors.black87
      ..strokeWidth = 2.0;

    // X o'qi
    canvas.drawLine(Offset(0, centerY), Offset(size.width, centerY), axisPaint);
    // Y o'qi
    canvas.drawLine(Offset(centerX, 0), Offset(centerX, size.height), axisPaint);

    // O'qlardagi raqamlar (Masshtab)
    final textPainter = TextPainter(
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    );
    final textStyle = TextStyle(
      color: Colors.black54,
      fontSize: 11,
      fontWeight: FontWeight.w500,
    );

    // O'qlardagi raqamlar uchun qadamni dinamik hisoblash
    // Scale kichik bo'lsa (uzoqlashtirilgan) -> katta qadam, scale katta bo'lsa (yaqinlashtirilgan) -> kichik qadam
    double labelStep = _niceStep(scale);

    // X o'qi raqamlari (labelStep qadam bilan)
    for (double i = labelStep; i <= (centerX / scale).floor(); i += labelStep) {
      _drawText(canvas, textPainter, textStyle, i.toStringAsFixed(i == i.truncateToDouble() ? 0 : 1), centerX + i * scale, centerY + 15);
      _drawText(canvas, textPainter, textStyle, (-i).toStringAsFixed(i == i.truncateToDouble() ? 0 : 1), centerX - i * scale, centerY + 15);
    }

    // Y o'qi raqamlari (labelStep qadam bilan)
    for (double i = labelStep; i <= (centerY / scale).floor(); i += labelStep) {
      _drawText(canvas, textPainter, textStyle, (-i).toStringAsFixed(i == i.truncateToDouble() ? 0 : 1), centerX - 22, centerY - i * scale + 4);
      _drawText(canvas, textPainter, textStyle, i.toStringAsFixed(i == i.truncateToDouble() ? 0 : 1), centerX - 17, centerY + i * scale + 4);
    }

    // 3. Kvadrat funksiya grafigini chizish (Parabola)
    final graphPaint = Paint()
      ..color = primaryColor // Ilova rangiga moslashadi
      ..strokeWidth = 3.0
      ..style = PaintingStyle.stroke;

    final path = Path();
    bool isFirst = true;

    // Ekranning chap chetidan o'ng chetigacha har bir kichik qadamda hisoblaymiz
    final step = 0.05; // Silliqlik uchun kichik qadam
    final startX = -centerX / scale;
    final endX = (size.width - centerX) / scale;

    for (double x = startX; x <= endX; x += step) {
      final y = a * x * x + b * x + c;
      
      // Koordinatalarni ekran o'lchamiga o'tkazish
      final px = centerX + x * scale;
      final py = centerY - y * scale; // Y o'qi tepaga qarab o'sishi uchun ayiramiz

      if (isFirst) {
        path.moveTo(px, py);
        isFirst = false;
      } else {
        path.lineTo(px, py);
      }
    }

    canvas.drawPath(path, graphPaint);
    
    // Cho'qqi nuqtasini belgilash (ixtiyoriy, professional ko'rinish uchun)
    if (a != 0) {
      final vertexX = -b / (2 * a);
      final vertexY = a * vertexX * vertexX + b * vertexX + c;
      final vPx = centerX + vertexX * scale;
      final vPy = centerY - vertexY * scale;

      // Faqat ekran ichida bo'lsa chizadi
      if (vPx >= 0 && vPx <= size.width && vPy >= 0 && vPy <= size.height) {
        final vertexPaint = Paint()..color = Colors.redAccent;
        canvas.drawCircle(Offset(vPx, vPy), 4.0, vertexPaint);
      }
    }
  }

  // Dinamik qadamni hisoblash: scale ga qarab chiroyli son qaytaradi
  double _niceStep(double scale) {
    // Har bir birlik uchun piksellar soni: scale
    // Ekranda taxminan 50-70 piksel oralab son qo'yish kerak
    // Qancha birlik 50 pikselga to'g'ri keladi: 50 / scale
    final rawStep = 55.0 / scale; // 55px oralab son qo'yish
    double magnitude = pow(10, (log(rawStep) / log(10)).floor()).toDouble();
    final residual = rawStep / magnitude;
    double niceStep;
    if (residual <= 1.5) {
      niceStep = 1 * magnitude;
    } else if (residual <= 3.5) {
      niceStep = 2 * magnitude;
    } else if (residual <= 7.5) {
      niceStep = 5 * magnitude;
    } else {
      niceStep = 10 * magnitude;
    }
    return niceStep;
  }

  void _drawText(Canvas canvas, TextPainter textPainter, TextStyle style, String text, double x, double y) {
    textPainter.text = TextSpan(text: text, style: style);
    textPainter.layout();
    textPainter.paint(canvas, Offset(x - textPainter.width / 2, y));
  }

  @override
  bool shouldRepaint(covariant GraphPainter oldDelegate) {
    return oldDelegate.a != a || oldDelegate.b != b || oldDelegate.c != c || oldDelegate.scale != scale || oldDelegate.primaryColor != primaryColor;
  }
}