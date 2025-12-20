import 'dart:convert';
import 'package:flutter/material.dart';

class PropertyDraftModel {
  final String userId;
  final String step; // store PropertyStep.name instead of index
  final Map<String, dynamic> data;
  final bool completed;
  final DateTime? updatedAt;

  PropertyDraftModel({
    required this.userId,
    this.step = 'category', // default to first step
    required this.data,
    required this.completed,
    this.updatedAt,
  });

  PropertyDraftModel copyWith({
    String? userId,
    String? step,
    Map<String, dynamic>? data,
    bool? completed,
    DateTime? updatedAt,
  }) {
    return PropertyDraftModel(
      userId: userId ?? this.userId,
      step: step ?? this.step,
      data: data ?? this.data,
      completed: completed ?? this.completed,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  factory PropertyDraftModel.fromJson(Map<String, dynamic> json) {
    return PropertyDraftModel(
      userId: json['userId'] ?? '',
      step: json['step'] ?? 'category',
      data: json['data'] != null ? Map<String, dynamic>.from(json['data']) : {},
      completed: json['completed'] ?? false,
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'step': step,
      'data': data,
      'completed': completed,
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }

  String toRawJson() => json.encode(toJson());

  factory PropertyDraftModel.fromRawJson(String source) =>
      PropertyDraftModel.fromJson(json.decode(source));

  /// Convert step string to PropertyStep enum
  PropertyStep get stepEnum {
    return PropertyStep.values.firstWhere(
      (e) => e.name == step,
      orElse: () => PropertyStep.category,
    );
  }
}

enum PropertyStep {
  category,
  about,
  interior,
  financial,
  location,
  essentials,
  facilities,
  features,
  rules,
  contact,
  images,
  video,
}

class StepPage {
  final PropertyStep step;
  final Widget page;

  StepPage(this.step, this.page);
}
