part of 'tasks_bloc.dart';

@immutable
sealed class TasksEvent {}

class AddNewTaskEvent extends TasksEvent {
  final TaskModel taskModel;
  final bool? generatePlans; // <-- Add flag

  AddNewTaskEvent({required this.taskModel, this.generatePlans});
}

class FetchTaskEvent extends TasksEvent {
  final bool? shouldGeneratePlans;

  FetchTaskEvent({this.shouldGeneratePlans});
}

class SortTaskEvent extends TasksEvent {
  final int sortOption;

  SortTaskEvent({required this.sortOption});
}

class UpdateTaskEvent extends TasksEvent {
  final TaskModel taskModel;
  final bool? generatePlans; // <-- Add flag

  UpdateTaskEvent({required this.taskModel, this.generatePlans});
}

class DeleteTaskEvent extends TasksEvent {
  final TaskModel taskModel;

  DeleteTaskEvent({required this.taskModel});
}

class SearchTaskEvent extends TasksEvent {
  final String keywords;

  SearchTaskEvent({required this.keywords});
}

class ClearTasksEvent extends TasksEvent {}

class SetTasksEvent extends TasksEvent {
  final List<TaskModel> tasks;
  final bool shouldGeneratePlans;

  SetTasksEvent(this.tasks, {this.shouldGeneratePlans = false});

  SetTasksEvent copyWith({List<TaskModel>? tasks, bool? shouldGeneratePlans}) {
    return SetTasksEvent(
      tasks ?? this.tasks,
      shouldGeneratePlans: shouldGeneratePlans ?? this.shouldGeneratePlans,
    );
  }
}
