import 'dart:convert';
import 'package:flutter/material.dart';

class Reminder {
  final int id;
  final TimeOfDay time;
  final String title;
  final String body;

  Reminder({
    required this.id,
    required this.time,
    required this.title,
    required this.body,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'hour': time.hour,
        'minute': time.minute,
        'title': title,
        'body': body,
      };

  factory Reminder.fromJson(Map<String, dynamic> json) => Reminder(
        id: json['id'] as int,
        time: TimeOfDay(hour: json['hour'] as int, minute: json['minute'] as int),
        title: json['title'] as String,
        body: json['body'] as String,
      );

  static String serializeList(List<Reminder> list) =>
      jsonEncode(list.map((r) => r.toJson()).toList());

  static List<Reminder> deserializeList(String jsonString) {
    if (jsonString.isEmpty) return [];
    final List<dynamic> list = jsonDecode(jsonString);
    return list.map((e) => Reminder.fromJson(e as Map<String, dynamic>)).toList();
  }
}
