import 'package:flutter/foundation.dart';

/// Immutable domain model representing an item on the home screen.
@immutable
class ItemModel {
  const ItemModel({
    required this.id,
    required this.title,
    required this.subtitle,
    this.isCompleted = false,
  });

  final String id;
  final String title;
  final String subtitle;
  final bool isCompleted;

  factory ItemModel.fromJson(Map<String, dynamic> json) {
    final userId = json['userId'];
    final subtitle = json['subtitle'] as String? ??
        (userId != null ? 'User #$userId • Todo #${json['id']}' : '');
    return ItemModel(
      id: '${json['id']}',
      title: json['title'] as String? ?? '',
      subtitle: subtitle,
      isCompleted:
          json['completed'] as bool? ?? json['isCompleted'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'title': title,
      'subtitle': subtitle,
      'completed': isCompleted,
    };
  }

  ItemModel copyWith({
    String? id,
    String? title,
    String? subtitle,
    bool? isCompleted,
  }) {
    return ItemModel(
      id: id ?? this.id,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ItemModel &&
        other.id == id &&
        other.title == title &&
        other.subtitle == subtitle &&
        other.isCompleted == isCompleted;
  }

  @override
  int get hashCode => Object.hash(id, title, subtitle, isCompleted);
}
