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
    return ItemModel(
      id: json['id'] as String,
      title: json['title'] as String,
      subtitle: json['subtitle'] as String,
      isCompleted: json['isCompleted'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'title': title,
      'subtitle': subtitle,
      'isCompleted': isCompleted,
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
