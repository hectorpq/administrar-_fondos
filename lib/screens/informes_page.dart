import 'package:flutter/material.dart';
import 'package:administrar_app/models/transaction.dart';
import 'package:administrar_app/widgets/line_chart_widget.dart';
import 'package:administrar_app/widgets/category_pie_chart.dart';
import 'package:intl/intl.dart';

class InformesPage extends StatefulWidget {
  final List<Transaction> transactions;

  const InformesPage({super.key, required this.transactions});

  @override
  State<InformesPage> createState() => _InformesPageState();
}

class _InformesPageState extends State<InformesPage> {
  int selectedTabIndex = 1; // 0: Todos, 1: Gastos, 2: Ingresos

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            _buildTabs(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildStatsCards(),
                    const SizedBox(height: 24),
                    _buildLineChart(),
                    const SizedBox(height: 24),
                    _buildCategoryAnalysis(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            'Informes',
            style: TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: const Color(0xFF1E1E1E),
              borderRadius: BorderRadius.circular(12),
            ),
            child: IconButton(
              onPressed: () {
                _showDateRangePicker();
              },
              icon: const Icon(
                Icons.calendar_today_outlined,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabs() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.circular(25),
      ),
      child: Row(
        children: [
          _buildTab('Todos los libros', 0),
          _buildTab('Gastos', 1),
          _buildTab('Ingresos', 2),
        ],
      ),
    );
  }

  Widget _buildTab(String title, int index) {
    final isSelected = selectedTabIndex == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => selectedTabIndex = index),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFFFF6B6B) : Colors.transparent,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: isSelected ? Colors.white : Colors.grey[400],
              fontSize: 14,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatsCards() {
    List<Transaction> filteredTransactions = _getFilteredTransactions();

    final gastos = filteredTransactions
        .where((t) => t.type == TransactionType.gasto)
        .fold(0.0, (sum, t) => sum + t.amount);

    final ingresos = filteredTransactions
        .where((t) => t.type == TransactionType.ingreso)
        .fold(0.0, (sum, t) => sum + t.amount);

    final gastosTransactions = filteredTransactions
        .where((t) => t.type == TransactionType.gasto)
        .toList();
    final promedio = gastosTransactions.isNotEmpty
        ? gastos / gastosTransactions.length
        : 0.0;

    final balance = ingresos - gastos;

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                selectedTabIndex == 2 ? 'Total Ingresos' : 'Total Gastos',
                selectedTabIndex == 2 ? ingresos : gastos,
                selectedTabIndex == 2 ? Icons.trending_up : Icons.trending_down,
                selectedTabIndex == 2 ? Colors.green[400]! : Colors.red[400]!,
                selectedTabIndex == 2 ? '+15.2%' : '-8.4%',
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildStatCard(
                'Promedio',
                selectedTabIndex == 2
                    ? (filteredTransactions
                              .where((t) => t.type == TransactionType.ingreso)
                              .isNotEmpty
                          ? ingresos /
                                filteredTransactions
                                    .where(
                                      (t) => t.type == TransactionType.ingreso,
                                    )
                                    .length
                          : 0.0)
                    : promedio,
                Icons.bar_chart,
                const Color(0xFFFF6B6B),
                '+5.1%',
              ),
            ),
          ],
        ),
        if (selectedTabIndex == 0) ...[
          const SizedBox(height: 16),
          _buildBalanceCard(balance),
        ],
      ],
    );
  }

  Widget _buildStatCard(
    String title,
    double value,
    IconData icon,
    Color color,
    String percentage,
  ) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey[800]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, color: color, size: 24),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      percentage.startsWith('+')
                          ? Icons.arrow_upward
                          : Icons.arrow_downward,
                      color: color,
                      size: 12,
                    ),
                    const SizedBox(width: 2),
                    Text(
                      percentage,
                      style: TextStyle(
                        color: color,
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(title, style: TextStyle(color: Colors.grey[400], fontSize: 14)),
          const SizedBox(height: 4),
          Text(
            'S/. ${NumberFormat('#,##0.00').format(value)}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBalanceCard(double balance) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: balance >= 0
              ? [Colors.green[400]!, Colors.green[600]!]
              : [Colors.red[400]!, Colors.red[600]!],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: (balance >= 0 ? Colors.green[400]! : Colors.red[400]!)
                .withOpacity(0.3),
            spreadRadius: 0,
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          const Text(
            'Balance Neto',
            style: TextStyle(color: Colors.white70, fontSize: 16),
          ),
          const SizedBox(height: 8),
          Text(
            'S/. ${NumberFormat('#,##0.00').format(balance)}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            balance >= 0 ? 'Superávit este mes' : 'Déficit este mes',
            style: const TextStyle(color: Colors.white70, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildLineChart() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey[800]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Tendencia Mensual',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFFF6B6B).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: Color(0xFFFF6B6B),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      selectedTabIndex == 0
                          ? 'Balance'
                          : selectedTabIndex == 1
                          ? 'Gastos'
                          : 'Ingresos',
                      style: const TextStyle(
                        color: Color(0xFFFF6B6B),
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 200,
            child: LineChartWidget(
              transactions: _getFilteredTransactions(),
              showType: selectedTabIndex == 0
                  ? null
                  : selectedTabIndex == 1
                  ? TransactionType.gasto
                  : TransactionType.ingreso,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryAnalysis() {
    List<Transaction> filteredTransactions = _getFilteredTransactions();

    if (selectedTabIndex == 2) {
      return _buildIncomeSourcesAnalysis(filteredTransactions);
    }

    final gastos = filteredTransactions
        .where((t) => t.type == TransactionType.gasto)
        .toList();

    if (gastos.isEmpty) {
      return _buildEmptyAnalysis();
    }

    // Agrupar por categoría
    final categoryTotals = <TransactionCategory, double>{};
    for (final transaction in gastos) {
      categoryTotals[transaction.category] =
          (categoryTotals[transaction.category] ?? 0) + transaction.amount;
    }

    final totalGastos = categoryTotals.values.fold(
      0.0,
      (sum, amount) => sum + amount,
    );

    // Ordenar categorías por monto (mayor a menor)
    final sortedCategories = categoryTotals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey[800]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Clasificación por categoría',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                '${sortedCategories.length} categorías',
                style: TextStyle(color: Colors.grey[400], fontSize: 12),
              ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(height: 200, child: CategoryPieChart(transactions: gastos)),
          const SizedBox(height: 20),
          // Mostrar cada categoría
          for (int i = 0; i < sortedCategories.length; i++)
            _buildCategoryItem(
              sortedCategories[i].key.emoji,
              sortedCategories[i].key.displayName,
              (sortedCategories[i].value / totalGastos * 100),
              sortedCategories[i].value,
              Color(sortedCategories[i].key.colorValue),
            ),
          const SizedBox(height: 16),
          _buildCategorySummary(sortedCategories.length, totalGastos),
        ],
      ),
    );
  }

  Widget _buildIncomeSourcesAnalysis(List<Transaction> transactions) {
    final ingresos = transactions
        .where((t) => t.type == TransactionType.ingreso)
        .toList();

    if (ingresos.isEmpty) {
      return _buildEmptyAnalysis();
    }

    final categoryTotals = <TransactionCategory, double>{};
    for (final transaction in ingresos) {
      categoryTotals[transaction.category] =
          (categoryTotals[transaction.category] ?? 0) + transaction.amount;
    }

    final totalIngresos = categoryTotals.values.fold(
      0.0,
      (sum, amount) => sum + amount,
    );
    final sortedCategories = categoryTotals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey[800]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Fuentes de Ingresos',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 20),
          for (int i = 0; i < sortedCategories.length; i++)
            _buildIncomeSourceItem(
              sortedCategories[i].key.emoji,
              sortedCategories[i].key.displayName,
              (sortedCategories[i].value / totalIngresos * 100),
              sortedCategories[i].value,
              Colors.green[400]!,
            ),
        ],
      ),
    );
  }

  Widget _buildEmptyAnalysis() {
    return Container(
      padding: const EdgeInsets.all(40),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey[800]!),
      ),
      child: Center(
        child: Column(
          children: [
            Icon(
              selectedTabIndex == 1
                  ? Icons.pie_chart_outline
                  : Icons.bar_chart_outlined,
              size: 64,
              color: Colors.grey[600],
            ),
            const SizedBox(height: 16),
            Text(
              'Sin datos para analizar',
              style: TextStyle(
                color: Colors.grey[400],
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              selectedTabIndex == 1
                  ? 'Agrega algunos gastos para ver el análisis por categorías'
                  : 'Agrega algunos ingresos para ver las fuentes',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey[600], fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryItem(
    String emoji,
    String name,
    double percentage,
    double amount,
    Color color,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Center(
              child: Text(emoji, style: const TextStyle(fontSize: 20)),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Text(
                      '${percentage.toStringAsFixed(1)}%',
                      style: TextStyle(
                        color: Colors.grey[400],
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      flex: (percentage * 10).round().clamp(1, 1000),
                      child: Container(
                        height: 4,
                        decoration: BoxDecoration(
                          color: color,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    Expanded(
                      flex: ((100 - percentage) * 10).round().clamp(1, 1000),
                      child: Container(
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.grey[800],
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'S/. ${NumberFormat('#,##0.00').format(amount)}',
                  style: TextStyle(color: Colors.grey[400], fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIncomeSourceItem(
    String emoji,
    String name,
    double percentage,
    double amount,
    Color color,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Center(
              child: Text(emoji, style: const TextStyle(fontSize: 20)),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'S/. ${NumberFormat('#,##0.00').format(amount)}',
                  style: TextStyle(
                    color: color,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          Text(
            '${percentage.toStringAsFixed(1)}%',
            style: TextStyle(
              color: color,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategorySummary(int categoryCount, double total) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFF6B6B).withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFFF6B6B).withOpacity(0.2)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.insights_outlined,
            color: Color(0xFFFF6B6B),
            size: 24,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Resumen del Análisis',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '$categoryCount categorías • Total: S/. ${NumberFormat('#,##0.00').format(total)}',
                  style: TextStyle(color: Colors.grey[400], fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<Transaction> _getFilteredTransactions() {
    switch (selectedTabIndex) {
      case 0: // Todos
        return widget.transactions;
      case 1: // Gastos
        return widget.transactions
            .where((t) => t.type == TransactionType.gasto)
            .toList();
      case 2: // Ingresos
        return widget.transactions
            .where((t) => t.type == TransactionType.ingreso)
            .toList();
      default:
        return widget.transactions;
    }
  }

  void _showDateRangePicker() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        title: const Text(
          'Seleccionar Periodo',
          style: TextStyle(color: Colors.white),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildDateRangeOption('Este mes', true),
            _buildDateRangeOption('Últimos 3 meses', false),
            _buildDateRangeOption('Últimos 6 meses', false),
            _buildDateRangeOption('Este año', false),
            _buildDateRangeOption('Personalizado', false),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFF6B6B),
            ),
            child: const Text('Aplicar'),
          ),
        ],
      ),
    );
  }

  Widget _buildDateRangeOption(String title, bool isSelected) {
    return ListTile(
      title: Text(title, style: const TextStyle(color: Colors.white)),
      leading: Radio<bool>(
        value: true,
        groupValue: isSelected,
        onChanged: (_) {},
        activeColor: const Color(0xFFFF6B6B),
      ),
      onTap: () {},
    );
  }
}
