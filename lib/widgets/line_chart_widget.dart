import 'package:flutter/material.dart';
import 'package:administrar_app/models/transaction.dart';

class LineChartWidget extends StatelessWidget {
  final List<Transaction> transactions;
  final TransactionType? showType;

  const LineChartWidget({super.key, required this.transactions, this.showType});

  @override
  Widget build(BuildContext context) {
    if (transactions.isEmpty) {
      return _buildEmptyChart();
    }

    return CustomPaint(
      painter: LineChartPainter(transactions: transactions, showType: showType),
      child: Container(),
    );
  }

  Widget _buildEmptyChart() {
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFF2A2A2A),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.show_chart, size: 48, color: Colors.grey[600]),
            const SizedBox(height: 12),
            Text(
              'Sin datos para mostrar',
              style: TextStyle(color: Colors.grey[400], fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }
}

class LineChartPainter extends CustomPainter {
  final List<Transaction> transactions;
  final TransactionType? showType;

  LineChartPainter({required this.transactions, this.showType});

  @override
  void paint(Canvas canvas, Size size) {
    if (transactions.isEmpty) return;

    // Agrupar transacciones por mes
    final monthlyData = <int, double>{};

    for (final transaction in transactions) {
      final month = transaction.date.month;

      if (showType == null) {
        // Balance: ingresos - gastos
        final amount = transaction.type == TransactionType.ingreso
            ? transaction.amount
            : -transaction.amount;
        monthlyData[month] = (monthlyData[month] ?? 0) + amount;
      } else if (transaction.type == showType) {
        monthlyData[month] = (monthlyData[month] ?? 0) + transaction.amount;
      }
    }

    if (monthlyData.isEmpty) return;

    // Configuración del gráfico
    final padding = 40.0;
    final chartWidth = size.width - (padding * 2);
    final chartHeight = size.height - (padding * 2);

    // Encontrar valores máximos y mínimos
    final values = monthlyData.values.toList();
    final maxValue = values.reduce((a, b) => a > b ? a : b);
    final minValue = values.reduce((a, b) => a < b ? a : b);
    final valueRange = maxValue - minValue;

    if (valueRange == 0) return;

    // Dibujar líneas de cuadrícula
    _drawGrid(canvas, size, padding);

    // Dibujar línea principal
    _drawLine(
      canvas,
      monthlyData,
      chartWidth,
      chartHeight,
      padding,
      minValue,
      valueRange,
    );

    // Dibujar puntos
    _drawPoints(
      canvas,
      monthlyData,
      chartWidth,
      chartHeight,
      padding,
      minValue,
      valueRange,
    );

    // Dibujar etiquetas de meses
    _drawLabels(canvas, monthlyData, chartWidth, padding, size.height);
  }

  void _drawGrid(Canvas canvas, Size size, double padding) {
    final paint = Paint()
      ..color = Colors.grey[800]!
      ..strokeWidth = 0.5;

    // Líneas horizontales
    for (int i = 0; i <= 4; i++) {
      final y = padding + (size.height - padding * 2) * i / 4;
      canvas.drawLine(
        Offset(padding, y),
        Offset(size.width - padding, y),
        paint,
      );
    }

    // Líneas verticales
    for (int i = 1; i <= 9; i++) {
      final x = padding + (size.width - padding * 2) * i / 10;
      canvas.drawLine(
        Offset(x, padding),
        Offset(x, size.height - padding),
        paint,
      );
    }
  }

  void _drawLine(
    Canvas canvas,
    Map<int, double> data,
    double chartWidth,
    double chartHeight,
    double padding,
    double minValue,
    double valueRange,
  ) {
    final paint = Paint()
      ..color = const Color(0xFFFF6B6B)
      ..strokeWidth = 3.0
      ..style = PaintingStyle.stroke;

    final path = Path();
    bool first = true;

    final sortedEntries = data.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));

    for (final entry in sortedEntries) {
      final x = padding + (chartWidth * (entry.key - 1) / 8);
      final normalizedValue = (entry.value - minValue) / valueRange;
      final y = padding + chartHeight - (normalizedValue * chartHeight);

      if (first) {
        path.moveTo(x, y);
        first = false;
      } else {
        path.lineTo(x, y);
      }
    }

    canvas.drawPath(path, paint);
  }

  void _drawPoints(
    Canvas canvas,
    Map<int, double> data,
    double chartWidth,
    double chartHeight,
    double padding,
    double minValue,
    double valueRange,
  ) {
    final paint = Paint()
      ..color = const Color(0xFFFF6B6B)
      ..style = PaintingStyle.fill;

    final borderPaint = Paint()
      ..color = const Color(0xFF1E1E1E)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final sortedEntries = data.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));

    for (final entry in sortedEntries) {
      final x = padding + (chartWidth * (entry.key - 1) / 8);
      final normalizedValue = (entry.value - minValue) / valueRange;
      final y = padding + chartHeight - (normalizedValue * chartHeight);

      canvas.drawCircle(Offset(x, y), 6, paint);
      canvas.drawCircle(Offset(x, y), 6, borderPaint);
    }
  }

  void _drawLabels(
    Canvas canvas,
    Map<int, double> data,
    double chartWidth,
    double padding,
    double height,
  ) {
    const textStyle = TextStyle(color: Colors.grey, fontSize: 12);

    final sortedEntries = data.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));

    for (final entry in sortedEntries) {
      final x = padding + (chartWidth * (entry.key - 1) / 8);

      final textPainter = TextPainter(
        text: TextSpan(text: entry.key.toString(), style: textStyle),
        textDirection: TextDirection.ltr,
      );

      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(x - textPainter.width / 2, height - padding + 10),
      );
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => true;
}
