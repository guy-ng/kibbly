import 'package:flutter/material.dart';
import '../l10n/app_strings.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart' hide Family;
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/models.dart';
import '../providers/providers.dart';

class ShoppingListScreen extends ConsumerStatefulWidget {
  const ShoppingListScreen({super.key});

  @override
  ConsumerState<ShoppingListScreen> createState() => _ShoppingListScreenState();
}

class _ShoppingListScreenState extends ConsumerState<ShoppingListScreen> {
  final _itemController = TextEditingController();
  final _quantityController = TextEditingController();
  ShoppingCategory _selectedCategory = ShoppingCategory.groceries;
  bool _showCompleted = false;

  @override
  void dispose() {
    _itemController.dispose();
    _quantityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final member = ref.watch(currentMemberProvider);
    final familyId = member.valueOrNull?.familyId;

    return Scaffold(
      body: Column(
        children: [
          // ── Header ──
          Container(
            width: double.infinity,
            padding: EdgeInsets.only(
              top: MediaQuery.of(context).padding.top + 16,
              left: 20,
              right: 20,
              bottom: 20,
            ),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF2D1B69), Color(0xFF4A42DB), Color(0xFF6C63FF)],
              ),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(24),
                bottomRight: Radius.circular(24),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  s.shoppingListTitle,
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  s.shoppingListSubtitle,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.white.withOpacity(0.7),
                  ),
                ),
              ],
            ),
          ),

          // ── Toggle completed ──
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                _filterChip(s.pendingTab, !_showCompleted, () {
                  setState(() => _showCompleted = false);
                }),
                const SizedBox(width: 8),
                _filterChip(s.doneCheckTab, _showCompleted, () {
                  setState(() => _showCompleted = true);
                }),
                const Spacer(),
                if (_showCompleted)
                  TextButton.icon(
                    onPressed: () => _clearCompleted(familyId),
                    icon: const Icon(Icons.delete_sweep, size: 18),
                    label: Text(s.clearDone),
                    style: TextButton.styleFrom(foregroundColor: Colors.red),
                  ),
              ],
            ),
          ),

          // ── List ──
          Expanded(
            child: familyId == null
                ? const Center(child: CircularProgressIndicator())
                : StreamBuilder<QuerySnapshot>(
                    stream: FirebaseFirestore.instance
                        .collection('shopping_items')
                        .where('familyId', isEqualTo: familyId)
                        .where('isDone', isEqualTo: _showCompleted)
                        .orderBy('createdAt', descending: !_showCompleted)
                        .snapshots(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }

                      final items = snapshot.data?.docs
                              .map((doc) => ShoppingItem.fromFirestore(doc))
                              .toList() ??
                          [];

                      if (items.isEmpty) {
                        return Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                _showCompleted ? '🛍️' : '🛒',
                                style: const TextStyle(fontSize: 64),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                _showCompleted
                                    ? s.noCompletedItemsYet
                                    : s.shoppingListEmpty,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Colors.grey[600],
                                ),
                              ),
                            ],
                          ),
                        );
                      }

                      // Group by category
                      final grouped = <ShoppingCategory, List<ShoppingItem>>{};
                      for (final item in items) {
                        grouped.putIfAbsent(item.category, () => []).add(item);
                      }

                      return ListView(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        children: grouped.entries.map((entry) {
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(top: 16, bottom: 8),
                                child: Text(
                                  '${entry.value.first.categoryEmoji} ${entry.value.first.categoryName}',
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF4A42DB),
                                  ),
                                ),
                              ),
                              ...entry.value.map((item) => _buildItemTile(item)),
                            ],
                          );
                        }).toList(),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddItemSheet(familyId),
        backgroundColor: const Color(0xFF6C63FF),
        icon: const Icon(Icons.add, color: Colors.white),
        label: Text(
          s.addItem,
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }

  Widget _filterChip(String label, bool selected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFF6C63FF) : Colors.grey[200],
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.white : Colors.grey[600],
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _buildItemTile(ShoppingItem item) {
    final s = AppStrings.of(context);
    return Dismissible(
      key: Key(item.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: AlignmentDirectional.centerEnd,
        padding: const EdgeInsetsDirectional.only(end: 20),
        margin: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          color: Colors.red[400],
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      onDismissed: (_) => _deleteItem(item),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: ListTile(
          leading: GestureDetector(
            onTap: () => _toggleItem(item),
            child: Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: item.isDone ? const Color(0xFF4CAF50) : Colors.grey[200],
                border: Border.all(
                  color: item.isDone ? const Color(0xFF4CAF50) : Colors.grey[400]!,
                  width: 2,
                ),
              ),
              child: item.isDone
                  ? const Icon(Icons.check, color: Colors.white, size: 18)
                  : null,
            ),
          ),
          title: Text(
            item.quantity != null && item.quantity!.isNotEmpty
                ? '${item.name} (${item.quantity})'
                : item.name,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              decoration: item.isDone ? TextDecoration.lineThrough : null,
              color: item.isDone ? Colors.grey : Colors.black87,
            ),
          ),
          subtitle: Text(
            item.isDone
                ? s.doneByLabel(item.doneByName ?? s.someoneLabel)
                : s.addedByLabel(item.addedByName),
            style: TextStyle(
              fontSize: 12,
              color: item.isDone ? const Color(0xFF4CAF50) : Colors.grey[500],
            ),
          ),
          trailing: item.isDone
              ? null
              : IconButton(
                  icon: Icon(Icons.shopping_cart_checkout,
                      color: Colors.grey[400], size: 20),
                  onPressed: () => _toggleItem(item),
                ),
        ),
      ),
    );
  }

  void _showAddItemSheet(String? familyId) {
    if (familyId == null) return;
    _itemController.clear();
    _quantityController.clear();
    _selectedCategory = ShoppingCategory.groceries;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          final s = AppStrings.of(ctx);
          return Container(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
              top: 20,
              left: 20,
              right: 20,
            ),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Handle bar
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  '🛒 ${s.addItem}',
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 16),

                // Item name
                TextField(
                  controller: _itemController,
                  autofocus: true,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(
                    hintText: s.whatDoYouNeed,
                    filled: true,
                    fillColor: Colors.grey[100],
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    prefixIcon: const Icon(Icons.shopping_bag_outlined),
                  ),
                ),
                const SizedBox(height: 12),

                // Quantity
                TextField(
                  controller: _quantityController,
                  decoration: InputDecoration(
                    hintText: s.quantityHint,
                    filled: true,
                    fillColor: Colors.grey[100],
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    prefixIcon: const Icon(Icons.numbers),
                  ),
                ),
                const SizedBox(height: 16),

                // Category picker
                Text(s.categoryLabel,
                    style: const TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                Row(
                  children: ShoppingCategory.values.map((cat) {
                    final isSelected = _selectedCategory == cat;
                    final item = ShoppingItem(
                      id: '',
                      familyId: '',
                      name: '',
                      category: cat,
                      addedById: '',
                      addedByName: '',
                      createdAt: DateTime.now(),
                    );
                    return Expanded(
                      child: GestureDetector(
                        onTap: () => setSheetState(() => _selectedCategory = cat),
                        child: Container(
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? const Color(0xFF6C63FF).withOpacity(0.15)
                                : Colors.grey[100],
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isSelected
                                  ? const Color(0xFF6C63FF)
                                  : Colors.transparent,
                              width: 2,
                            ),
                          ),
                          child: Column(
                            children: [
                              Text(item.categoryEmoji,
                                  style: const TextStyle(fontSize: 20)),
                              const SizedBox(height: 4),
                              Text(
                                item.categoryName,
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  color: isSelected
                                      ? const Color(0xFF6C63FF)
                                      : Colors.grey[600],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 20),

                // Add button
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: () => _addItem(familyId, ctx),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF6C63FF),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: Text(
                      s.addToList,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _addItem(String familyId, BuildContext ctx) async {
    final name = _itemController.text.trim();
    if (name.isEmpty) return;

    final member = ref.read(currentMemberProvider).valueOrNull;
    if (member == null) return;

    await FirebaseFirestore.instance.collection('shopping_items').add(
      ShoppingItem(
        id: '',
        familyId: familyId,
        name: name,
        quantity: _quantityController.text.trim().isEmpty
            ? null
            : _quantityController.text.trim(),
        category: _selectedCategory,
        addedById: member.id,
        addedByName: member.displayName,
        createdAt: DateTime.now(),
      ).toFirestore(),
    );

    if (mounted) Navigator.pop(ctx);
    _itemController.clear();
    _quantityController.clear();
  }

  Future<void> _toggleItem(ShoppingItem item) async {
    final member = ref.read(currentMemberProvider).valueOrNull;
    await FirebaseFirestore.instance
        .collection('shopping_items')
        .doc(item.id)
        .update({
      'isDone': !item.isDone,
      'doneById': !item.isDone ? member?.id : null,
      'doneByName': !item.isDone ? member?.displayName : null,
      'completedAt': !item.isDone ? Timestamp.now() : null,
    });
  }

  Future<void> _deleteItem(ShoppingItem item) async {
    await FirebaseFirestore.instance
        .collection('shopping_items')
        .doc(item.id)
        .delete();
  }

  Future<void> _clearCompleted(String? familyId) async {
    if (familyId == null) return;
    final s = AppStrings.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(s.clearDoneItemsTitle),
        content: Text(s.clearDoneItemsBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(s.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: Text(s.clearButton),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    final batch = FirebaseFirestore.instance.batch();
    final docs = await FirebaseFirestore.instance
        .collection('shopping_items')
        .where('familyId', isEqualTo: familyId)
        .where('isDone', isEqualTo: true)
        .get();

    for (final doc in docs.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();
  }
}
