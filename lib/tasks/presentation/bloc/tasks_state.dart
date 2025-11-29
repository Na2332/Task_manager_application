part of 'tasks_bloc.dart';

@immutable
sealed class TasksState {}

class FetchTasksSuccess extends TasksState {
  final List<TaskModel> tasks;
  final bool isSearching;
  final bool shouldGeneratePlans; // New flag to indicate plan generation

  FetchTasksSuccess({
    required this.tasks,
    this.isSearching = false,
    this.shouldGeneratePlans = false,
  });

  FetchTasksSuccess copyWith({
    List<TaskModel>? tasks,
    bool? isSearching,
    bool? shouldGeneratePlans,
  }) {
    return FetchTasksSuccess(
      tasks: tasks ?? this.tasks,
      isSearching: isSearching ?? this.isSearching,
      shouldGeneratePlans: shouldGeneratePlans ?? this.shouldGeneratePlans,
    );
  }
}

final class AddTasksSuccess extends TasksState {}

final class LoadTaskFailure extends TasksState {
  final String error;

  LoadTaskFailure({required this.error});
}

final class AddTaskFailure extends TasksState {
  final String error;

  AddTaskFailure({required this.error});
}

final class TasksLoading extends TasksState {}

final class UpdateTaskFailure extends TasksState {
  final String error;

  UpdateTaskFailure({required this.error});
}

final class UpdateTaskSuccess extends TasksState {}
