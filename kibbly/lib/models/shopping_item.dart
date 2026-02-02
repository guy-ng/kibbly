import 'package:cloud_firestore/cloud_firestore.dart';

enum ShoppingCategory {
  groceries,  // 🥬
  household,  // 🏠
  school,     // 📚
  other,      // 📦
}

class ShoppingItem {
  final String id;
  final String familyId;
  final String name;
  final String? quantity;
  final ShoppingCategory category;
  final String addedById;
  final String addedByName;
  final bool isDone;
  final String? doneById;
  final String? doneByName;
  final DateTime createdAt;
  final DateTime? completedAt;

  ShoppingItem({
    required this.id,
    required this.familyId,
    required this.name,
    this.quantity,
    this.category = ShoppingCategory.groceries,
    required this.addedById,
    required this.addedByName,
    this.isDone = false,
    this.doneById,
    this.doneByName,
    required this.createdAt,
    this.completedAt,
  });

  String get categoryEmoji {
    switch (category) {
      case ShoppingCategory.groceries: return '🥬';
      case ShoppingCategory.household: return '🏠';
      case ShoppingCategory.school: return '📚';
      case ShoppingCategory.other: return '📦';
    }
  }

  String get categoryName {
    switch (category) {
      case ShoppingCategory.groceries: return 'Groceries';
      case ShoppingCategory.household: return 'Household';
      case ShoppingCategory.school: return 'School';
      case ShoppingCategory.other: return 'Other';
    }
  }

  factory ShoppingItem.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ShoppingItem(
      id: doc.id,
      familyId: data['familyId'] ?? '',
      name: data['name'] ?? '',
      quantity: data['quantity'],
      category: ShoppingCategory.values.firstWhere(
        (c) => c.name == data['category'],
        orElse: () => ShoppingCategory.groceries,
      ),
      addedById: data['addedById'] ?? '',
      addedByName: data['addedByName'] ?? '',
      isDone: data['isDone'] ?? false,
      doneById: data['doneById'],
      doneByName: data['doneByName'],
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      completedAt: (data['completedAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'familyId': familyId,
      'name': name,
      'quantity': quantity,
      'category': category.name,
      'addedById': addedById,
      'addedByName': addedByName,
      'isDone': isDone,
      'doneById': doneById,
      'doneByName': doneByName,
      'createdAt': Timestamp.fromDate(createdAt),
      'completedAt': completedAt != null ? Timestamp.fromDate(completedAt!) : null,
    };
  }

  ShoppingItem copyWith({
    String? name,
    String? quantity,
    ShoppingCategory? category,
    bool? isDone,
    String? doneById,
    String? doneByName,
    DateTime? completedAt,
  }) {
    return ShoppingItem(
      id: id,
      familyId: familyId,
      name: name ?? this.name,
      quantity: quantity ?? this.quantity,
      category: category ?? this.category,
      addedById: addedById,
      addedByName: addedByName,
      isDone: isDone ?? this.isDone,
      doneById: doneById ?? this.doneById,
      doneByName: doneByName ?? this.doneByName,
      createdAt: createdAt,
      completedAt: completedAt ?? this.completedAt,
    );
  }
}
