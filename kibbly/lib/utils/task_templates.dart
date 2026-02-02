import 'package:flutter/widgets.dart';
import '../l10n/app_strings.dart';

/// Pre-built task templates for quick setup during onboarding
/// Each template includes a name, icon, category, and suggested difficulty

class TaskTemplate {
  final String title; // English key for lookup
  final String icon;
  final String category; // maps to TaskCategory
  final String difficulty; // maps to TaskDifficulty
  final String timeSlot; // maps to TaskTimeSlot

  const TaskTemplate({
    required this.title,
    required this.icon,
    required this.category,
    required this.difficulty,
    required this.timeSlot,
  });

  /// Get the localized title for this template
  String localizedTitle(BuildContext context) {
    final strings = AppStrings.of(context);
    return strings.taskTemplateTitles[title] ?? title;
  }
}

class TaskTemplates {
  static const List<TaskTemplate> all = [
    // ── Kitchen 🍽️ ──────────────────────────────
    TaskTemplate(
      title: 'Load Dishwasher',
      icon: '🍽️',
      category: 'kitchen',
      difficulty: 'medium',
      timeSlot: 'evening',
    ),
    TaskTemplate(
      title: 'Unload Dishwasher',
      icon: '✨',
      category: 'kitchen',
      difficulty: 'easy',
      timeSlot: 'morning',
    ),
    TaskTemplate(
      title: 'Set the Table',
      icon: '🍴',
      category: 'kitchen',
      difficulty: 'easy',
      timeSlot: 'evening',
    ),
    TaskTemplate(
      title: 'Clear the Table',
      icon: '🧹',
      category: 'kitchen',
      difficulty: 'easy',
      timeSlot: 'evening',
    ),
    TaskTemplate(
      title: 'Wash Dishes',
      icon: '🧽',
      category: 'kitchen',
      difficulty: 'medium',
      timeSlot: 'evening',
    ),
    TaskTemplate(
      title: 'Wipe Kitchen Counters',
      icon: '🧼',
      category: 'kitchen',
      difficulty: 'easy',
      timeSlot: 'evening',
    ),
    TaskTemplate(
      title: 'Take Out Garbage',
      icon: '🗑️',
      category: 'kitchen',
      difficulty: 'easy',
      timeSlot: 'evening',
    ),
    TaskTemplate(
      title: 'Take Out Recycling',
      icon: '♻️',
      category: 'kitchen',
      difficulty: 'easy',
      timeSlot: 'anytime',
    ),

    // ── Laundry 👕 ──────────────────────────────
    TaskTemplate(
      title: 'Put Laundry In Washer',
      icon: '👕',
      category: 'laundry',
      difficulty: 'easy',
      timeSlot: 'morning',
    ),
    TaskTemplate(
      title: 'Move Laundry to Dryer',
      icon: '🌀',
      category: 'laundry',
      difficulty: 'easy',
      timeSlot: 'afternoon',
    ),
    TaskTemplate(
      title: 'Fold Laundry',
      icon: '👔',
      category: 'laundry',
      difficulty: 'medium',
      timeSlot: 'afternoon',
    ),
    TaskTemplate(
      title: 'Put Away Clothes',
      icon: '🗄️',
      category: 'laundry',
      difficulty: 'easy',
      timeSlot: 'afternoon',
    ),
    TaskTemplate(
      title: 'Iron Clothes',
      icon: '♨️',
      category: 'laundry',
      difficulty: 'hard',
      timeSlot: 'anytime',
    ),
    TaskTemplate(
      title: 'Hang Laundry to Dry',
      icon: '🧺',
      category: 'laundry',
      difficulty: 'medium',
      timeSlot: 'morning',
    ),

    // ── Bedroom 🛏️ ──────────────────────────────
    TaskTemplate(
      title: 'Make Your Bed',
      icon: '🛏️',
      category: 'bedroom',
      difficulty: 'easy',
      timeSlot: 'morning',
    ),
    TaskTemplate(
      title: 'Tidy Your Room',
      icon: '🧸',
      category: 'bedroom',
      difficulty: 'medium',
      timeSlot: 'evening',
    ),
    TaskTemplate(
      title: 'Organize Closet',
      icon: '👚',
      category: 'bedroom',
      difficulty: 'hard',
      timeSlot: 'anytime',
    ),
    TaskTemplate(
      title: 'Change Bed Sheets',
      icon: '🛌',
      category: 'bedroom',
      difficulty: 'medium',
      timeSlot: 'anytime',
    ),
    TaskTemplate(
      title: 'Put Away Toys',
      icon: '🎮',
      category: 'bedroom',
      difficulty: 'easy',
      timeSlot: 'evening',
    ),

    // ── Bathroom 🚿 ──────────────────────────────
    TaskTemplate(
      title: 'Clean Bathroom Sink',
      icon: '🚰',
      category: 'bathroom',
      difficulty: 'easy',
      timeSlot: 'anytime',
    ),
    TaskTemplate(
      title: 'Clean Toilet',
      icon: '🚽',
      category: 'bathroom',
      difficulty: 'medium',
      timeSlot: 'anytime',
    ),
    TaskTemplate(
      title: 'Clean Shower / Bathtub',
      icon: '🚿',
      category: 'bathroom',
      difficulty: 'hard',
      timeSlot: 'anytime',
    ),
    TaskTemplate(
      title: 'Replace Towels',
      icon: '🧻',
      category: 'bathroom',
      difficulty: 'easy',
      timeSlot: 'morning',
    ),
    TaskTemplate(
      title: 'Mop Bathroom Floor',
      icon: '🧹',
      category: 'bathroom',
      difficulty: 'medium',
      timeSlot: 'anytime',
    ),

    // ── Yard / Outdoor 🌿 ────────────────────────
    TaskTemplate(
      title: 'Water Plants',
      icon: '🌱',
      category: 'yard',
      difficulty: 'easy',
      timeSlot: 'morning',
    ),
    TaskTemplate(
      title: 'Mow the Lawn',
      icon: '🌿',
      category: 'yard',
      difficulty: 'hard',
      timeSlot: 'morning',
    ),
    TaskTemplate(
      title: 'Sweep Porch / Patio',
      icon: '🏡',
      category: 'yard',
      difficulty: 'medium',
      timeSlot: 'afternoon',
    ),
    TaskTemplate(
      title: 'Take In Mail / Packages',
      icon: '📦',
      category: 'yard',
      difficulty: 'easy',
      timeSlot: 'afternoon',
    ),
    TaskTemplate(
      title: 'Walk the Dog',
      icon: '🐕',
      category: 'pets',
      difficulty: 'medium',
      timeSlot: 'morning',
    ),

    // ── Pets 🐾 ──────────────────────────────────
    TaskTemplate(
      title: 'Feed the Pet',
      icon: '🐾',
      category: 'pets',
      difficulty: 'easy',
      timeSlot: 'morning',
    ),
    TaskTemplate(
      title: 'Clean Litter Box',
      icon: '🐱',
      category: 'pets',
      difficulty: 'medium',
      timeSlot: 'evening',
    ),
    TaskTemplate(
      title: 'Brush the Pet',
      icon: '🦮',
      category: 'pets',
      difficulty: 'easy',
      timeSlot: 'anytime',
    ),
    TaskTemplate(
      title: 'Refill Water Bowl',
      icon: '💧',
      category: 'pets',
      difficulty: 'easy',
      timeSlot: 'morning',
    ),

    // ── General 🏠 ───────────────────────────────
    TaskTemplate(
      title: 'Vacuum Living Room',
      icon: '🧹',
      category: 'general',
      difficulty: 'medium',
      timeSlot: 'afternoon',
    ),
    TaskTemplate(
      title: 'Mop Floors',
      icon: '🫧',
      category: 'general',
      difficulty: 'hard',
      timeSlot: 'afternoon',
    ),
    TaskTemplate(
      title: 'Dust Furniture',
      icon: '✨',
      category: 'general',
      difficulty: 'easy',
      timeSlot: 'afternoon',
    ),
    TaskTemplate(
      title: 'Organize Bookshelf',
      icon: '📚',
      category: 'general',
      difficulty: 'medium',
      timeSlot: 'anytime',
    ),
    TaskTemplate(
      title: 'Wipe Windows',
      icon: '🪟',
      category: 'general',
      difficulty: 'medium',
      timeSlot: 'anytime',
    ),
    TaskTemplate(
      title: 'Sort Mail',
      icon: '📬',
      category: 'general',
      difficulty: 'easy',
      timeSlot: 'afternoon',
    ),
    TaskTemplate(
      title: 'Do Homework',
      icon: '📝',
      category: 'general',
      difficulty: 'medium',
      timeSlot: 'afternoon',
    ),
    TaskTemplate(
      title: 'Practice Instrument',
      icon: '🎵',
      category: 'general',
      difficulty: 'medium',
      timeSlot: 'afternoon',
    ),
    TaskTemplate(
      title: 'Pack School Bag',
      icon: '🎒',
      category: 'general',
      difficulty: 'easy',
      timeSlot: 'evening',
    ),
    TaskTemplate(
      title: 'Prepare Lunch Box',
      icon: '🥪',
      category: 'kitchen',
      difficulty: 'medium',
      timeSlot: 'evening',
    ),
  ];

  /// Get templates filtered by category
  static List<TaskTemplate> byCategory(String category) {
    return all.where((t) => t.category == category).toList();
  }

  /// Category display info with icons
  static const Map<String, String> categoryIcons = {
    'kitchen': '🍽️',
    'bathroom': '🚿',
    'bedroom': '🛏️',
    'laundry': '👕',
    'yard': '🌿',
    'pets': '🐾',
    'general': '🏠',
  };

  /// Get localized category names
  static Map<String, String> localizedCategoryNames(BuildContext context) {
    return AppStrings.of(context).categoryNames;
  }

  static const Map<String, String> categoryNames = {
    'kitchen': 'Kitchen',
    'bathroom': 'Bathroom',
    'bedroom': 'Bedroom',
    'laundry': 'Laundry',
    'yard': 'Yard & Outdoor',
    'pets': 'Pets',
    'general': 'General',
  };
}
