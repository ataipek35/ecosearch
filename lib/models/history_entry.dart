import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'product.dart';

class HistoryEntry {
  final String id;
  final String title;
  final String detail;
  final String recentDetail;
  final String category;
  final String group;
  final String? productId;
  final String? barcode;
  final String? query;
  final DateTime createdAt;

  const HistoryEntry({
    required this.id,
    required this.title,
    required this.detail,
    required this.recentDetail,
    required this.category,
    required this.group,
    required this.createdAt,
    this.productId,
    this.barcode,
    this.query,
  });

  IconData get icon {
    switch (category.toLowerCase()) {
      case 'soap':
      case 'detergent':
        return Icons.water_drop_outlined;
      case 't-shirts':
      case 'apparel':
        return Icons.checkroom_outlined;
      default:
        return Icons.inventory_2_outlined;
    }
  }

  String get dayLabel {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final entryDay = DateTime(createdAt.year, createdAt.month, createdAt.day);
    final diff = today.difference(entryDay).inDays;
    if (diff <= 0) return 'Today';
    if (diff == 1) return 'Yesterday';
    return date;
  }

  String get date {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return '${months[createdAt.month - 1]} ${createdAt.day}';
  }

  factory HistoryEntry.fromProduct(
    Product product, {
    required String source,
  }) {
    final now = DateTime.now();
    final timeStr = _formatTime(now);
    return HistoryEntry(
      id: '',
      title: product.name,
      detail: '${product.subtitle.isNotEmpty ? product.subtitle : product.category} · $source · $timeStr',
      recentDetail: product.subtitle.isNotEmpty ? product.subtitle : product.category,
      category: product.category,
      group: _groupForCategory(product.category),
      productId: product.id,
      barcode: product.barcode,
      query: product.name,
      createdAt: now,
    );
  }

  factory HistoryEntry.fromQuery(String query) {
    final now = DateTime.now();
    final trimmed = query.trim();
    final category = _inferCategory(trimmed);
    return HistoryEntry(
      id: '',
      title: trimmed,
      detail: 'Text search · ${_formatTime(now)}',
      recentDetail: 'Text search · $category',
      category: category,
      group: _groupForCategory(category),
      query: trimmed,
      createdAt: now,
    );
  }

  factory HistoryEntry.fromMap(Map<String, dynamic> map, {String? id}) {
    final category = (map['category'] as String?)?.trim().isNotEmpty == true
        ? (map['category'] as String).trim()
        : 'Food';
    return HistoryEntry(
      id: id ?? (map['id'] as String?) ?? '',
      title: (map['title'] as String?)?.trim().isNotEmpty == true
          ? (map['title'] as String).trim()
          : 'Search item',
      detail: (map['detail'] as String?) ?? '',
      recentDetail: (map['recentDetail'] as String?) ?? category,
      category: category,
      group: (map['group'] as String?)?.trim().isNotEmpty == true
          ? (map['group'] as String).trim()
          : _groupForCategory(category),
      productId: map['productId'] as String?,
      barcode: map['barcode']?.toString(),
      query: map['query'] as String?,
      createdAt: _parseDateTime(map['createdAt']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'detail': detail,
      'recentDetail': recentDetail,
      'category': category,
      'group': group,
      'productId': productId,
      'barcode': barcode,
      'query': query,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  static DateTime _parseDateTime(dynamic raw) {
    if (raw is Timestamp) return raw.toDate();
    if (raw is DateTime) return raw;
    if (raw is int) return DateTime.fromMillisecondsSinceEpoch(raw);
    if (raw is String) return DateTime.tryParse(raw) ?? DateTime.now();
    return DateTime.now();
  }

  static String _formatTime(DateTime dt) {
    final hour12 = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final minute = dt.minute.toString().padLeft(2, '0');
    final period = dt.hour >= 12 ? 'PM' : 'AM';
    return '$hour12:$minute $period';
  }

  static String _groupForCategory(String category) {
    switch (category.toLowerCase()) {
      case 'soap':
        return 'Liquid soap & detergent';
      case 't-shirts':
        return 'T-shirts';
      default:
        return 'Packaged food';
    }
  }

  static String _inferCategory(String query) {
    final lower = query.toLowerCase();
    if (lower.contains('soap') ||
        lower.contains('detergent') ||
        lower.contains('wash') ||
        lower.contains('shampoo')) {
      return 'Soap';
    }
    if (lower.contains('shirt') || lower.contains('cotton')) {
      return 'T-shirts';
    }
    return 'Food';
  }
}
