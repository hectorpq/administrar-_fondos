import 'package:flutter/material.dart';
import 'package:administrar_app/models/transaction.dart';
import 'dart:math' as math;

class CategoryPieChart extends StatelessWidget {
  final List<Transaction> transactions;

  const CategoryPieChart({super.key, required this.transactions});

  @override
  Widget build(BuildContext context) {
    if (transactions.isEmpty) {
      return _buildEmptyChart();
    }

    return CustomPaint(
      painter: PieChartPainter(transactions: transactions),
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
            Icon(Icons.pie_chart_outline, size: 48, color: Colors.grey[600]),
            const SizedBox(height: 12),
            Text(
              'Sin categorías para mostrar',
              style: TextStyle(color: Colors.grey[400], fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }
}

class PieChartPainter extends CustomPainter {
  final List<Transaction> transactions;

  PieChartPainter({required this.transactions});

  @override
  void paint(Canvas canvas, Size size) {
    if (transactions.isEmpty) return;

    // Agrupar transacciones por categoría
    final categoryTotals = <TransactionCategory, double>{};
    for (final transaction in transactions) {
      categoryTotals[transaction.category] =
          (categoryTotals[transaction.category] ?? 0) + transaction.amount;
    }

    final total = categoryTotals.values.fold(
      0.0,
      (sum, amount) => sum + amount,
    );
    if (total == 0) return;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 3;

    double startAngle = -math.pi / 2; // Empezar desde arriba

    // Ordenar categorías por monto (mayor a menor)
    final sortedCategories = categoryTotals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    for (final entry in sortedCategories) {
      final percentage = entry.value / total;
      final sweepAngle = 2 * math.pi * percentage;

      // Dibujar segmento
      final paint = Paint()
        ..color = Color(entry.key.colorValue)
        ..style = PaintingStyle.fill;

      final rect = Rect.fromCircle(center: center, radius: radius);

      canvas.drawArc(rect, startAngle, sweepAngle, true, paint);

      // Dibujar borde
      final borderPaint = Paint()
        ..color = const Color(0xFF1E1E1E)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2;

      canvas.drawArc(rect, startAngle, sweepAngle, true, borderPaint);

      startAngle += sweepAngle;
    }

    // Dibujar círculo central
    final centerPaint = Paint()
      ..color = const Color(0xFF1E1E1E)
      ..style = PaintingStyle.fill;

    canvas.drawCircle(center, radius * 0.4, centerPaint);

    // Dibujar texto central
    final textStyle = TextStyle(
      color: Colors.grey[400],
      fontSize: 12,
      fontWeight: FontWeight.w500,
    );

    final textPainter = TextPainter(
      text: TextSpan(
        text: '${sortedCategories.length}\nCategorías',
        style: textStyle,
      ),
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.center,
    );

    textPainter.layout();
    textPainter.paint(
      canvas,
      Offset(
        center.dx - textPainter.width / 2,
        center.dy - textPainter.height / 2,
      ),
    );
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => true;
}
