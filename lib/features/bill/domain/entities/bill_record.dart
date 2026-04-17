enum BillType {
  income,
  expense,
}

enum BillCategory {
  meals,
  transport,
  entertainment,
  shopping,
  daily,
  housing,
  travel,
  medical,
  salary,
  bonus,
  gift,
  other,
}

class BillRecord {
  const BillRecord({
    required this.id,
    required this.type,
    required this.category,
    required this.amount,
    required this.note,
    required this.createdAt,
  });

  final String id;
  final BillType type;
  final BillCategory category;
  final double amount;
  final String note;
  final DateTime createdAt;
}

class BillPeriodSummary {
  const BillPeriodSummary({
    required this.incomeTotal,
    required this.expenseTotal,
    required this.balance,
    required this.expenseByCategory,
    required this.recordCount,
  });

  const BillPeriodSummary.empty()
      : incomeTotal = 0,
        expenseTotal = 0,
        balance = 0,
        expenseByCategory = const <BillCategory, double>{},
        recordCount = 0;

  final double incomeTotal;
  final double expenseTotal;
  final double balance;
  final Map<BillCategory, double> expenseByCategory;
  final int recordCount;
}

class BillSummary {
  const BillSummary({
    required this.overall,
    required this.currentWeek,
    required this.currentMonth,
  });

  const BillSummary.empty()
      : overall = const BillPeriodSummary.empty(),
        currentWeek = const BillPeriodSummary.empty(),
        currentMonth = const BillPeriodSummary.empty();

  final BillPeriodSummary overall;
  final BillPeriodSummary currentWeek;
  final BillPeriodSummary currentMonth;
}

extension BillCategoryX on BillCategory {
  String get label {
    switch (this) {
      case BillCategory.meals:
        return 'Meals';
      case BillCategory.transport:
        return 'Transport';
      case BillCategory.entertainment:
        return 'Entertainment';
      case BillCategory.shopping:
        return 'Shopping';
      case BillCategory.daily:
        return 'Daily';
      case BillCategory.housing:
        return 'Housing';
      case BillCategory.travel:
        return 'Travel';
      case BillCategory.medical:
        return 'Medical';
      case BillCategory.salary:
        return 'Salary';
      case BillCategory.bonus:
        return 'Bonus';
      case BillCategory.gift:
        return 'Gift';
      case BillCategory.other:
        return 'Other';
    }
  }

  static List<BillCategory> availableFor(BillType type) {
    if (type == BillType.income) {
      return const <BillCategory>[
        BillCategory.salary,
        BillCategory.bonus,
        BillCategory.gift,
        BillCategory.other,
      ];
    }
    return const <BillCategory>[
      BillCategory.meals,
      BillCategory.transport,
      BillCategory.entertainment,
      BillCategory.shopping,
      BillCategory.daily,
      BillCategory.housing,
      BillCategory.travel,
      BillCategory.medical,
      BillCategory.other,
    ];
  }
}
