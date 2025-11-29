import 'package:flutter/foundation.dart';
import 'package:task_manager_app/tasks/data/local/data_sources/tasks_data_provider.dart';
import 'package:task_manager_app/tasks/data/local/model/task_model.dart';

class TaskRepository {
  final TaskDataProvider taskDataProvider;

  TaskRepository({required this.taskDataProvider});

  Future<List<TaskModel>> getTasks() async {
    try {
      final tasks = await taskDataProvider.getTasks();
      debugPrint('Repository getTasks returned ${tasks.length} tasks');
      return tasks;
    } catch (e) {
      debugPrint('Repository getTasks error: $e');
      return []; // Always return empty list, never throw
    }
  }

  Future<void> createNewTask(TaskModel taskModel) async {
    return await taskDataProvider.createTask(taskModel);
  }

  Future<List<TaskModel>> updateTask(TaskModel taskModel) async {
    return await taskDataProvider.updateTask(taskModel);
  }

  Future<List<TaskModel>> deleteTask(TaskModel taskModel) async {
    return await taskDataProvider.deleteTask(taskModel);
  }

  Future<List<TaskModel>> sortTasks(int sortOption) async {
    return await taskDataProvider.sortTasks(sortOption);
  }

  Future<List<TaskModel>> searchTasks(String search) async {
    return await taskDataProvider.searchTasks(search);
  }

  Future<void> saveTaskOrder(List<TaskModel> orderedTasks) async {
    return await taskDataProvider.saveTaskOrder(orderedTasks);
  }

  generatePlans() {}
}
