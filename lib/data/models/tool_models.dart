enum ToolCondition { good, worn, needRepair }

extension ToolConditionExt on ToolCondition {
  String get label {
    switch (this) {
      case ToolCondition.good:
        return 'Good';
      case ToolCondition.worn:
        return 'Worn';
      case ToolCondition.needRepair:
        return 'Need repair';
    }
  }
}

enum ToolStatus { available, taken }

extension ToolStatusExt on ToolStatus {
  String get label => this == ToolStatus.available ? 'Available' : 'Taken';
}

class StorageLocation {
  final String id;
  final String title;
  final String description;
  final String imageUrl;

  const StorageLocation({
    required this.id,
    required this.title,
    required this.description,
    required this.imageUrl,
  });
}

class ToolItem {
  final String id;
  final String code;
  final String name;
  final String modelSubtitle;
  final String category; // Electrical, Manual, Garden
  final String locationId;
  final ToolCondition condition;
  final ToolStatus status;
  final String imageUrl;
  final String? borrowerName;
  final String? expectedReturnDate;

  const ToolItem({
    required this.id,
    required this.code,
    required this.name,
    this.modelSubtitle = '',
    required this.category,
    required this.locationId,
    required this.condition,
    required this.status,
    required this.imageUrl,
    this.borrowerName,
    this.expectedReturnDate,
  });

  ToolItem copyWith({
    String? name,
    String? modelSubtitle,
    String? category,
    String? locationId,
    ToolCondition? condition,
    ToolStatus? status,
    String? imageUrl,
    String? borrowerName,
    String? expectedReturnDate,
    bool clearBorrower = false,
  }) {
    return ToolItem(
      id: id,
      code: code,
      name: name ?? this.name,
      modelSubtitle: modelSubtitle ?? this.modelSubtitle,
      category: category ?? this.category,
      locationId: locationId ?? this.locationId,
      condition: condition ?? this.condition,
      status: status ?? this.status,
      imageUrl: imageUrl ?? this.imageUrl,
      borrowerName: clearBorrower ? null : (borrowerName ?? this.borrowerName),
      expectedReturnDate: clearBorrower
          ? null
          : (expectedReturnDate ?? this.expectedReturnDate),
    );
  }
}

class UsageHistoryLog {
  final String id;
  final String toolId;
  final String toolName;
  final String toolImageUrl;
  final String borrowerName;
  final String takenDate;
  final String expectedReturnDate;
  final String? returnedDate;
  final String notes;
  final ToolCondition? conditionAfterReturn;

  bool get isReturned => returnedDate != null;

  const UsageHistoryLog({
    required this.id,
    required this.toolId,
    required this.toolName,
    required this.toolImageUrl,
    required this.borrowerName,
    required this.takenDate,
    required this.expectedReturnDate,
    this.returnedDate,
    required this.notes,
    this.conditionAfterReturn,
  });

  UsageHistoryLog copyWith({
    String? returnedDate,
    ToolCondition? conditionAfterReturn,
  }) {
    return UsageHistoryLog(
      id: id,
      toolId: toolId,
      toolName: toolName,
      toolImageUrl: toolImageUrl,
      borrowerName: borrowerName,
      takenDate: takenDate,
      expectedReturnDate: expectedReturnDate,
      returnedDate: returnedDate ?? this.returnedDate,
      notes: notes,
      conditionAfterReturn: conditionAfterReturn ?? this.conditionAfterReturn,
    );
  }
}