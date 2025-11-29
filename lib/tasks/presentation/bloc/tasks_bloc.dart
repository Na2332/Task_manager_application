import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:task_manager_app/utils/session_manager.dart';

import '../../data/local/model/task_model.dart';
import '../../data/repository/task_repository.dart';

part 'tasks_event.dart';

part 'tasks_state.dart';

class TasksBloc extends Bloc<TasksEvent, TasksState> {
  final TaskRepository taskRepository;
  List<TaskModel> _allTasks = []; // Store all tasks for filtering
  SessionManager sessionManager = SessionManager();

  TasksBloc(this.taskRepository) : super(FetchTasksSuccess(tasks: const [])) {
    on<AddNewTaskEvent>(_addNewTask);
    on<FetchTaskEvent>(_fetchTasks);
    on<UpdateTaskEvent>(_updateTask);
    on<DeleteTaskEvent>(_deleteTask);
    on<SortTaskEvent>(_sortTasks);
    on<SearchTaskEvent>(_searchTasks);
    on<FilterTaskEvent>(_filterTasks);
    on<UpdateTaskOrderEvent>(_updateTaskOrder);
    on<GeneratePlansEvent>(_generatePlans);
    on<ClearTasksEvent>((event, emit) {
      emit(FetchTasksSuccess(tasks: []));
    });
    on<SetTasksEvent>((event, emit) {
      emit(FetchTasksSuccess(
        tasks: event.tasks,
        shouldGeneratePlans: event.shouldGeneratePlans,
      ));
    });
  }

  _addNewTask(AddNewTaskEvent event, Emitter<TasksState> emit) async {
    emit(TasksLoading());
    try {
      // Save task locally (even if not logged in)
      await taskRepository.createNewTask(event.taskModel);
      // reload authoritative list from repository to avoid losing tasks
      final List<TaskModel> allTasks = await taskRepository.getTasks();

      emit(AddTasksSuccess());
      emit(FetchTasksSuccess(
        tasks: allTasks,
        shouldGeneratePlans: event.generatePlans ?? false,
      ));
      debugPrint('Emitted FetchTasksSuccess with ${allTasks.length} tasks and generatePlans=${event.generatePlans}');

      // If logged in, sync with remote DB
      final userId = await sessionManager.fetchUId(await sessionManager.getUsername());
      if (userId != null) {
      try {
        await sessionManager.fetchTasksFromDB(userId);
        final dbTasks = await taskRepository.getTasks();
        emit(FetchTasksSuccess(tasks: dbTasks, shouldGeneratePlans: event.generatePlans ?? false));
      } catch (e) {
        // If DB fetch fails, keep showing local tasks
      }
    }
    } catch (exception) {
      emit(AddTaskFailure(error: exception.toString()));
      // Optionally, emit FetchTasksSuccess with local tasks so UI is not stuck
      try {
        // Even on error, show local tasks so UI is not stuck
        final allTasks = await taskRepository.getTasks();
        emit(FetchTasksSuccess(tasks: allTasks));
      } catch (_) {
        emit(FetchTasksSuccess(tasks: []));
      }
    }
  }

  void _fetchTasks(FetchTaskEvent event, Emitter<TasksState> emit) async {
    emit(TasksLoading());
    try {
      final List<TaskModel> _allTasks =
          await taskRepository.getTasks(); // Store all tasks for filtering

      emit(
          FetchTasksSuccess(tasks: _allTasks, shouldGeneratePlans: event.shouldGeneratePlans ?? false));
      debugPrint('Emitted ${state.runtimeType} from _fetchTasks in tasks_bloc.dart with ${_allTasks.length} tasks and shouldGeneratePlans=${(state is FetchTasksSuccess) ? (state as FetchTasksSuccess).shouldGeneratePlans : 'N/A'}');
    } catch (exception) {
      emit(LoadTaskFailure(error: exception.toString()));
      try {
      // Fallback: show empty list instead of staying stuck
      emit(FetchTasksSuccess(tasks: []));
    } catch (_) {
      // If all else fails, emit empty success state
      emit(FetchTasksSuccess(tasks: []));
    }
    }
  }

  _updateTask(UpdateTaskEvent event, Emitter<TasksState> emit) async {
    try {
      if (event.taskModel.title.trim().isEmpty) {
        return emit(UpdateTaskFailure(error: 'Task title cannot be blank'));
      }
      if (event.taskModel.description.trim().isEmpty) {
        return emit(
            UpdateTaskFailure(error: 'Task description cannot be blank'));
      }
      if (event.taskModel.startDateTime == null &&
          event.taskModel.stopDateTime == null) {
        if (event.taskModel.selectDateTime == null) {
          return emit(AddTaskFailure(error: 'Missing task date'));
        }
      }
      if (event.taskModel.startTime == null &&
          event.taskModel.stopTime == null) {
        return emit(AddTaskFailure(error: 'Missing task time'));
      }

      emit(TasksLoading());
      final tasks = await taskRepository.updateTask(event.taskModel);
      emit(UpdateTaskSuccess());
      bool generatePlans = event.generatePlans ?? false;
      return emit(FetchTasksSuccess(
        tasks: tasks,
        shouldGeneratePlans: generatePlans,
      ));
    } catch (exception) {
      emit(UpdateTaskFailure(error: exception.toString()));
    }
  }

  _deleteTask(DeleteTaskEvent event, Emitter<TasksState> emit) async {
    emit(TasksLoading());
    try {
      List<TaskModel> tasks = await taskRepository.deleteTask(event.taskModel);
      tasks = await taskRepository.getTasks();
      emit(FetchTasksSuccess(tasks: tasks, shouldGeneratePlans: false));
    } catch (exception) {
      emit(LoadTaskFailure(error: exception.toString()));
    }
  }

  _sortTasks(SortTaskEvent event, Emitter<TasksState> emit) async {
    final tasks = await taskRepository.sortTasks(event.sortOption);
    return emit(FetchTasksSuccess(tasks: tasks));
  }

  _searchTasks(SearchTaskEvent event, Emitter<TasksState> emit) async {
    final tasks = await taskRepository.searchTasks(event.keywords);
    return emit(FetchTasksSuccess(tasks: tasks, isSearching: true));
  }

  _filterTasks(FilterTaskEvent event, Emitter<TasksState> emit) async {
    List<TaskModel> filteredTasks;

    if (event.filterOption == 1) {
      filteredTasks = _allTasks.where((task) => task.completed).toList();
    } else if (event.filterOption == 2) {
      filteredTasks = _allTasks.where((task) => !task.completed).toList();
    } else {
      filteredTasks = _allTasks;
    }

    emit(FetchTasksSuccess(tasks: filteredTasks, isSearching: false));
  }

  Future<void> _updateTaskOrder(
      UpdateTaskOrderEvent event, Emitter<TasksState> emit) async {
    try {
      // save the new order to the repository
      await taskRepository.saveTaskOrder(event.orderedTasks);
      emit(FetchTasksSuccess(
          tasks: event.orderedTasks, shouldGeneratePlans: false));
    } catch (e) {
      emit(UpdateTaskFailure(error: e.toString()));
    }
  }

  _generatePlans(GeneratePlansEvent event, Emitter<TasksState> emit) async {
    emit(TasksLoading());
    try {
      final tasks = await taskRepository.generatePlans();
      _allTasks = tasks; // Update all tasks after generating plans
      return emit(FetchTasksSuccess(tasks: tasks));
    } catch (exception) {
      emit(LoadTaskFailure(error: exception.toString()));
    }
  }

  void addTask(TaskModel taskModel) {
    add(AddNewTaskEvent(taskModel: taskModel));
  }
}

class FilterTaskEvent extends TasksEvent {
  final int filterOption; // 0: all, 1: completed, 2: pending
  FilterTaskEvent({required this.filterOption});
}

class UpdateTaskOrderEvent extends TasksEvent {
  final List<TaskModel> orderedTasks;
  UpdateTaskOrderEvent(this.orderedTasks);
}

class GeneratePlansEvent extends TasksEvent {}
