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

  static ToolCondition fromString(String? value) {
    return ToolCondition.values.firstWhere(
      (e) => e.name == value,
      orElse: () => ToolCondition.good,
    );
  }
}

enum ToolStatus { available, taken }

extension ToolStatusExt on ToolStatus {
  String get label => this == ToolStatus.available ? 'Available' : 'Taken';

  static ToolStatus fromString(String? value) {
    return ToolStatus.values.firstWhere(
      (e) => e.name == value,
      orElse: () => ToolStatus.available,
    );
  }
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

  Map<String, dynamic> toMap() => {
        'title': title,
        'description': description,
        'imageUrl': imageUrl,
      };

  factory StorageLocation.fromMap(String id, Map<String, dynamic> map) {
    return StorageLocation(
      id: id,
      title: map['title'] as String? ?? '',
      description: map['description'] as String? ?? '',
      imageUrl: map['imageUrl'] as String? ?? '',
    );
  }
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

  Map<String, dynamic> toMap() => {
        'code': code,
        'name': name,
        'modelSubtitle': modelSubtitle,
        'category': category,
        'locationId': locationId,
        'condition': condition.name,
        'status': status.name,
        'imageUrl': imageUrl,
        'borrowerName': borrowerName,
        'expectedReturnDate': expectedReturnDate,
      };

  factory ToolItem.fromMap(String id, Map<String, dynamic> map) {
    return ToolItem(
      id: id,
      code: map['code'] as String? ?? '',
      name: map['name'] as String? ?? '',
      modelSubtitle: map['modelSubtitle'] as String? ?? '',
      category: map['category'] as String? ?? 'Electrical',
      locationId: map['locationId'] as String? ?? '',
      condition: ToolConditionExt.fromString(map['condition'] as String?),
      status: ToolStatusExt.fromString(map['status'] as String?),
      imageUrl: map['imageUrl'] as String? ?? '',
      borrowerName: map['borrowerName'] as String?,
      expectedReturnDate: map['expectedReturnDate'] as String?,
    );
  }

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

  Map<String, dynamic> toMap() => {
        'toolId': toolId,
        'toolName': toolName,
        'toolImageUrl': toolImageUrl,
        'borrowerName': borrowerName,
        'takenDate': takenDate,
        'expectedReturnDate': expectedReturnDate,
        'returnedDate': returnedDate,
        'notes': notes,
        'conditionAfterReturn': conditionAfterReturn?.name,
      };

  factory UsageHistoryLog.fromMap(String id, Map<String, dynamic> map) {
    return UsageHistoryLog(
      id: id,
      toolId: map['toolId'] as String? ?? '',
      toolName: map['toolName'] as String? ?? '',
      toolImageUrl: map['toolImageUrl'] as String? ?? '',
      borrowerName: map['borrowerName'] as String? ?? '',
      takenDate: map['takenDate'] as String? ?? '',
      expectedReturnDate: map['expectedReturnDate'] as String? ?? '',
      returnedDate: map['returnedDate'] as String?,
      notes: map['notes'] as String? ?? '',
      conditionAfterReturn: map['conditionAfterReturn'] != null
          ? ToolConditionExt.fromString(map['conditionAfterReturn'] as String?)
          : null,
    );
  }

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