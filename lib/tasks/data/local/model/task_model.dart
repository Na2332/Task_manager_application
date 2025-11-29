import 'package:flutter/material.dart';

class TaskModel {
  String id;
  String title;
  String description;
  DateTime? startDateTime;
  DateTime? stopDateTime;
  DateTime? selectDateTime;
  TimeOfDay? startTime;
  TimeOfDay? stopTime;
  double priority;
  String? reminder;
  bool completed;
  DateTime? lastEdiedDateTime;
  final List<TaskModel>? tasksFind;

  TaskModel({
    required this.id,
    required this.title,
    required this.description,
    this.startDateTime,
    this.stopDateTime,
    this.selectDateTime,
    this.startTime,
    this.stopTime,
    required this.priority,
    this.reminder,
    this.completed = false,
    required this.lastEdiedDateTime,
    this.tasksFind,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'completed': completed,
      'startDateTime': startDateTime?.toIso8601String(),
      'stopDateTime': stopDateTime?.toIso8601String(),
      'selectDateTime': selectDateTime?.toIso8601String(),
      'startTime':
          startTime != null ? '${startTime!.hour}:${startTime!.minute}' : null,
      'stopTime':
          stopTime != null ? '${stopTime!.hour}:${stopTime!.minute}' : null,
      'priority': priority,
      'reminder': reminder,
      'last edited At': lastEdiedDateTime?.toIso8601String(),
    };
  }

  factory TaskModel.fromJson(Map<String, dynamic> json) {
    TimeOfDay? parseTime(String? timeString) {
      if (timeString == null) {
        return null;
      }
      final parts = timeString.split(':');
      if (parts.length != 2) {
        return null;
      }
      final hour = int.tryParse(parts[0]);
      final minute = int.tryParse(parts[1]);
      if (hour == null || minute == null) {
        return null;
      }
      return TimeOfDay(hour: hour, minute: minute);
    }

    return TaskModel(
        id: json['id'],
        title: json['title'],
        description: json['description'],
        completed: json['completed'],
        startDateTime: json['startDateTime'] != null
            ? DateTime.parse(json['startDateTime'])
            : null,
        stopDateTime: json['stopDateTime'] != null
            ? DateTime.parse(json['stopDateTime'])
            : null,
        selectDateTime: json['selectDateTime'] != null
            ? DateTime.parse(json['selectDateTime'])
            : null,
        startTime: parseTime(json['startTime']),
        stopTime: parseTime(json['stopTime']),
        priority: double.parse(json['priority'].toString()),
        reminder: json['reminder'],
        lastEdiedDateTime: json['lastEdiedDateTime'] != null
            ? DateTime.parse(json['lastEdiedDateTime'])
            : DateTime.now());
  }

  @override
  String toString() {
    return 'TaskModel{id: $id, title: $title, description: $description, '
        'startDateTime: $startDateTime, stopDateTime: $stopDateTime, '
        'selectDateTime: $selectDateTime, completed: $completed, '
        'startTime: $startTime, stopTime: $stopTime, '
        'priority: $priority, reminder: $reminder,'
        'last edited at: $lastEdiedDateTime,}';
  }

  int indexWhere(bool Function(TaskModel task) taskTest) {
    if (tasksFind == null) return -1;

    for (var i = 0; i < tasksFind!.length; i++) {
      if (taskTest(tasksFind![i])) {
        return i;
      }
    }
    return -1;
  }

  double getPriorityScore() {
    double score = 0.0;
    double weightSet = 0.0;
    double weightDue = 0.0;
    final now = DateTime.now();
    DateTime? taskDate = selectDateTime ?? stopDateTime;

    // Priority weight based on priority value
    weightSet = priority * 0.7;

    // Due date weight based on how soon the task is due
    if (taskDate != null) {
      // If task is overdue increase its weight
      if (taskDate.isBefore(now)) {
        final difference = taskDate.difference(now).inDays;
        weightDue = (1 + difference.abs()) * 0.3;
      } else {
        final difference = taskDate.difference(now).inDays;
        weightDue = (1 - (difference)) * 0.3;
      }

      
    }

    score = weightSet + weightDue;

    return score;
  }
}
