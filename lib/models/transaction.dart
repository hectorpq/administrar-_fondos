class Transaction {
  String id;
  String title;
  double amount;
  DateTime date;
  TransactionCategory category;
  TransactionType type; // ingreso o gasto

  Transaction({
    required this.id,
    required this.title,
    required this.amount,
    required this.date,
    required this.category,
    required this.type,
  });
}

enum TransactionType { gasto, ingreso }

enum TransactionCategory {
  comida,
  aperitivos,
  telefono,
  familia,
  efectivo,
  transporte,
  entretenimiento,
  salud,
  otros,
}

extension TransactionCategoryExtension on TransactionCategory {
  String get displayName {
    switch (this) {
      case TransactionCategory.comida:
        return 'Comida';
      case TransactionCategory.aperitivos:
        return 'Aperitivos';
      case TransactionCategory.telefono:
        return 'Teléfono';
      case TransactionCategory.familia:
        return 'Familia';
      case TransactionCategory.efectivo:
        return 'Efectivo';
      case TransactionCategory.transporte:
        return 'Transporte';
      case TransactionCategory.entretenimiento:
        return 'Entretenimiento';
      case TransactionCategory.salud:
        return 'Salud';
      case TransactionCategory.otros:
        return 'Otros';
    }
  }

  String get emoji {
    switch (this) {
      case TransactionCategory.comida:
        return '🍽️';
      case TransactionCategory.aperitivos:
        return '🍿';
      case TransactionCategory.telefono:
        return '📱';
      case TransactionCategory.familia:
        return '🏠';
      case TransactionCategory.efectivo:
        return '💰';
      case TransactionCategory.transporte:
        return '🚗';
      case TransactionCategory.entretenimiento:
        return '🎬';
      case TransactionCategory.salud:
        return '⚕️';
      case TransactionCategory.otros:
        return '📦';
    }
  }

  int get colorValue {
    switch (this) {
      case TransactionCategory.comida:
        return 0xFF4FC3F7; // Azul claro
      case TransactionCategory.aperitivos:
        return 0xFFFF9800; // Naranja
      case TransactionCategory.telefono:
        return 0xFF4CAF50; // Verde
      case TransactionCategory.familia:
        return 0xFF9C27B0; // Púrpura
      case TransactionCategory.efectivo:
        return 0xFFE91E63; // Rosa
      case TransactionCategory.transporte:
        return 0xFF009688; // Teal
      case TransactionCategory.entretenimiento:
        return 0xFFFF5722; // Naranja oscuro
      case TransactionCategory.salud:
        return 0xFF3F51B5; // Indigo
      case TransactionCategory.otros:
        return 0xFF757575; // Gris
    }
  }
}

extension TransactionTypeExtension on TransactionType {
  String get displayName {
    switch (this) {
      case TransactionType.gasto:
        return 'Gasto';
      case TransactionType.ingreso:
        return 'Ingreso';
    }
  }
}
