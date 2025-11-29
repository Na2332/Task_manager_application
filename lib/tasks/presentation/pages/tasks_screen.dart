import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:task_manager_app/components/custom_app_bar.dart';
import 'package:task_manager_app/tasks/data/local/data_sources/tasks_data_provider.dart';
import 'package:task_manager_app/tasks/data/local/model/task_model.dart';
import 'package:task_manager_app/tasks/data/repository/task_repository.dart';
import 'package:task_manager_app/tasks/presentation/bloc/tasks_bloc.dart';
import 'package:task_manager_app/components/build_text_field.dart';
import 'package:task_manager_app/tasks/presentation/pages/login_screen.dart';
import 'package:task_manager_app/tasks/presentation/widget/task_item_view.dart';
import 'package:task_manager_app/utils/color_palette.dart';
import 'package:task_manager_app/utils/session_manager.dart';
import 'package:task_manager_app/utils/util.dart';
import 'package:task_manager_app/utils/max_heap.dart';
import '../../../components/widgets.dart';
import '../../../routes/pages.dart';
import '../../../utils/font_sizes.dart';

class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key});

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  TextEditingController searchController = TextEditingController();
  TasksStore tasksStore = TasksStore();
  Map<int, dynamic> dataDB = {};
  SessionManager sessionManager = SessionManager();
  bool isLoading = true;
  DataDBHandler dataDBHandler = DataDBHandler();
  bool shouldGeneratePlans = false;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final state = context.read<TasksBloc>().state;

      if (state is FetchTasksSuccess) {
        setState(() {
          shouldGeneratePlans = state.shouldGeneratePlans;
        });
      } /* else {
        // show local tasks immediately make app works offline
        context.read<TasksBloc>().add(FetchTaskEvent());
      } */
    });

    // sync tasks with DB
    _loadTasks();
  }

  Future<void> _loadTasks() async {
    try {
      // Always show local tasks first
      context
          .read<TasksBloc>()
          .add(FetchTaskEvent(shouldGeneratePlans: shouldGeneratePlans));

      // Start DB sync in background (does not block UI)
      final userName = await sessionManager.getUsername();
      final userId = await sessionManager.fetchUId(userName);

      if (userId == null) {
        return;
      }

      try {
        // Fetch tasks from DB in the background
        await sessionManager
            .fetchTasksFromDB(userId)
            .timeout(const Duration(seconds: 10));
        final fetchedDataDB = tasksStore.getTasks();

        if (fetchedDataDB.isNotEmpty) {
          await dataDBHandler.handleTasks(
              fetchedDataDB, context.read<TasksBloc>());
        }
      } catch (e) {
        debugPrint('Fetch tasks error ($e) -> using local tasks');
      }
    } catch (e) {
      debugPrint('Unexpected error while loading tasks: $e');
    }
  }

  void forSorted(List<TaskModel> tasksList) {
    debugPrint('Generating suggested plan for tasks...');

    final heapT = MaxHeap<TaskModel>(
        (a, b) => (a.getPriorityScore()).compareTo(b.getPriorityScore()));
    heapT.buildHeap(tasksList);
    final unfinishedTasks = tasksList.where((t) => !t.completed).toList();
    final finishedTasks = tasksList.where((t) => t.completed).toList();

    final sortedTasksT = [...unfinishedTasks, ...finishedTasks];
    context.read<TasksBloc>().add(UpdateTaskOrderEvent(sortedTasksT));
  }

  @override
  Widget build(BuildContext context) {
    var size = MediaQuery.of(context).size;

    return AnnotatedRegion<SystemUiOverlayStyle>(
        value: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
        ),
        child: ScaffoldMessenger(
            child: Scaffold(
          appBar: CustomAppBar(
            title: 'Noties',
            titleColor: kWhiteColor,
            backgroundColor: kPrimaryColor,
            showBackArrow: false,
            actionWidgets: [
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: FutureBuilder(
                  future: () async {
                    final isOnline = await sessionManager.getLoginStatus();
                    final logInUser = await sessionManager.getUsername();
                    return {'isOnline': isOnline, 'logInUser': logInUser};
                  }(),
                  builder: (context, snapshot) {
                    final dbData = snapshot.data ?? {};
                    final isOnline = dbData['isOnline'] as bool? ?? false;
                    final logInUser =
                        dbData['logInUser'] as String? ?? 'Offline';
                    return Row(
                      children: [
                        isOnline
                            ? buildText(
                                logInUser,
                                kWhiteColor,
                                textMedium,
                                FontWeight.w500,
                                TextAlign.center,
                                TextOverflow.clip,
                              )
                            : TextButton(
                                onPressed: () {
                                  Navigator.pushReplacement(
                                      context,
                                      MaterialPageRoute(
                                          builder: (context) =>
                                              const LoginScreen()));
                                },
                                child: buildText(
                                  'Log In',
                                  kWhiteColor,
                                  textMedium,
                                  FontWeight.w500,
                                  TextAlign.center,
                                  TextOverflow.clip,
                                ),
                              ),
                        SizedBox(width: 8),
                        Container(
                          width: 15,
                          height: 15,
                          decoration: BoxDecoration(
                            color: isOnline ? Colors.green : kGrey0,
                            shape: BoxShape.circle,
                            border: Border.all(color: kBlackColor, width: 1),
                            boxShadow: [
                              BoxShadow(
                                color: isOnline ? Colors.green : kGrey0,
                                blurRadius: 5,
                              ),
                            ],
                          ),
                        ),
                        SizedBox(width: 5),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),

          //Page body
          body: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => FocusScope.of(context).unfocus(),
              child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: BlocConsumer<TasksBloc, TasksState>(
                      listener: (context, state) {
                    if (state is LoadTaskFailure) {
                      ScaffoldMessenger.of(context)
                          .showSnackBar(getSnackBar(state.error, kRed));
                    }

                    if (state is AddTaskFailure || state is UpdateTaskFailure) {
                      context.read<TasksBloc>().add(FetchTaskEvent(shouldGeneratePlans: false));
                    }
                  }, builder: (context, state) {
                    if (state is TasksLoading) {
                      return const Center(
                        child: CupertinoActivityIndicator(),
                      );
                    }

                    if (state is LoadTaskFailure) {
                      return Center(
                        child: buildText(
                            state.error,
                            kBlackColor,
                            textMedium,
                            FontWeight.normal,
                            TextAlign.center,
                            TextOverflow.clip),
                      );
                    }

                    //fetch tasks success -> show page
                    return Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: BuildTextField(
                                  hint: "Search recent task",
                                  controller: searchController,
                                  inputType: TextInputType.text,
                                  prefixIcon: const Icon(
                                    Icons.search,
                                    color: kGrey2,
                                  ),
                                  fillColor: kWhiteColor,
                                  onChange: (value) {
                                    context
                                        .read<TasksBloc>()
                                        .add(SearchTaskEvent(keywords: value));
                                  }),
                            ),
                          ],
                        ),
                        const SizedBox(
                          height: 20,
                        ),
                        // Show tasks list or empty state
                        Expanded(
                          child: Builder(
                            builder: (context) {
                              if (state is TasksLoading) {
                                return const Center(
                                  child: CupertinoActivityIndicator(),
                                );
                              }
                              if (state is LoadTaskFailure) {
                                return Center(
                                  child: buildText(
                                      state.error,
                                      kBlackColor,
                                      textMedium,
                                      FontWeight.normal,
                                      TextAlign.center,
                                      TextOverflow.clip),
                                );
                              }
                              if (state is FetchTasksSuccess) {
                                bool shouldGeneratePlans =
                                    state.shouldGeneratePlans;
                                List<TaskModel> tasksList =
                                    List<TaskModel>.from(state.tasks);

                                // Default sorting by createdAt descending
                                final unfinishedTasks = tasksList
                                    .where((t) => !t.completed)
                                    .toList();
                                final finishedTasks = tasksList
                                    .where((t) => t.completed)
                                    .toList();

                                List<TaskModel> displayTasks = [
                                  ...unfinishedTasks,
                                  ...finishedTasks
                                ];

                                debugPrint(
                                    'shouldGeneratePlans: $shouldGeneratePlans');

                                if (shouldGeneratePlans) {
                                  forSorted(tasksList);
                                  debugPrint(
                                      'Generated suggested plan for tasks.');
                                }

                                if (displayTasks.isNotEmpty ||
                                    state.isSearching) {
                                  return Column(
                                    children: [
                                      displayTasks.length >= 2
                                          ? Container(
                                              padding: EdgeInsets.all(10),
                                              decoration: BoxDecoration(
                                                border: Border(
                                                  bottom: BorderSide(
                                                      color: kGrey2, width: 1),
                                                ),
                                              ),
                                              child: Row(
                                                children: [
                                                  Padding(
                                                    padding: EdgeInsets.only(
                                                        right: 8.0,
                                                        bottom: 8.0),
                                                    child: Icon(
                                                        Icons.pending_actions),
                                                  ),
                                                  Text(
                                                    'Suggestions Plan.',
                                                    style: TextStyle(
                                                      decoration: TextDecoration
                                                          .underline,
                                                      fontSize: textExtraLarge,
                                                      color: kBlackColor,
                                                      fontWeight:
                                                          FontWeight.normal,
                                                      overflow:
                                                          TextOverflow.clip,
                                                    ),
                                                  ),
                                                  Spacer(),
                                                  TextButton.icon(
                                                    onPressed: () {
                                                      forSorted(tasksList);
                                                    },
                                                    label: Text('Refresh.'),
                                                    icon: Icon(
                                                        Icons.refresh_outlined),
                                                    style: TextButton.styleFrom(
                                                      foregroundColor:
                                                          kWhiteColor,
                                                      backgroundColor:
                                                          kPrimaryColor,
                                                      shape:
                                                          RoundedRectangleBorder(
                                                              borderRadius:
                                                                  BorderRadius
                                                                      .circular(
                                                                          15)),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            )
                                          : const SizedBox.shrink(),
                                      const SizedBox(height: 16),
                                      Expanded(
                                        child: ReorderableListView.builder(
                                          shrinkWrap: true,
                                          itemCount: displayTasks.length,
                                          onReorder: (oldIndex, newIndex) {
                                            List<TaskModel> reorderedTasks =
                                                List<TaskModel>.from(
                                                    displayTasks);

                                            if (newIndex > oldIndex) {
                                              newIndex -= 1;
                                            }
                                            final task = reorderedTasks
                                                .removeAt(oldIndex);
                                            reorderedTasks.insert(
                                                newIndex, task);
                                            context.read<TasksBloc>().add(
                                                UpdateTaskOrderEvent(
                                                    reorderedTasks));
                                          },
                                          itemBuilder: (context, index) {
                                            return Column(
                                              key: ValueKey(
                                                  displayTasks[index].id),
                                              children: [
                                                TaskItemView(
                                                  taskModel:
                                                      displayTasks[index],
                                                  index: index,
                                                ),
                                                const Divider(color: kGrey3),
                                              ],
                                            );
                                          },
                                        ),
                                      ),
                                    ],
                                  );
                                } else {
                                  // task empty
                                  return Center(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.center,
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        SvgPicture.asset(
                                          'assets/svgs/tasks.svg',
                                          height: size.height * .20,
                                          width: size.width,
                                        ),
                                        const SizedBox(
                                          height: 50,
                                        ),
                                        buildText(
                                            'Schedule your tasks',
                                            kBlackColor,
                                            textBold,
                                            FontWeight.w600,
                                            TextAlign.center,
                                            TextOverflow.clip),
                                        buildText(
                                            'Manage your task schedule easily\nand efficiently',
                                            kBlackColor.withOpacity(.5),
                                            textSmall,
                                            FontWeight.normal,
                                            TextAlign.center,
                                            TextOverflow.clip),
                                      ],
                                    ),
                                  );
                                }
                              }
                              return Container();
                            },
                          ),
                        )
                      ],
                    );
                    //return Container();
                  }))),

          //Add task button
          floatingActionButton: FloatingActionButton(
              backgroundColor: kPrimaryColor,
              child: const Icon(
                Icons.add_circle,
                color: kWhiteColor,
              ),
              onPressed: () async {
                final result =
                    await Navigator.pushNamed(context, Pages.createNewTask);
                if (result == true) {
                  // refresh after a successful save from NewTaskScreen
                  context.read<TasksBloc>().add(FetchTaskEvent(shouldGeneratePlans: true));
                }
              }),
        )));
  }
}

class DataDBHandler {
  SessionManager sessionManager = SessionManager();
  late TaskRepository taskRepository;
  late TasksBloc tasksBloc;

  Future<void> setUp() async {
    SharedPreferences preferences = await SharedPreferences.getInstance();
    taskRepository =
        TaskRepository(taskDataProvider: TaskDataProvider(preferences));
    tasksBloc = TasksBloc(taskRepository);
  }

  Future<void> handleTasks(
      Map<int, dynamic> dataDB, TasksBloc tasksBloc) async {
    final currentState = tasksBloc.state;
    final Map<String, TaskModel> latestTasks = {};

    Map<String, TaskModel> localTasks = {};
    if (currentState is FetchTasksSuccess) {
      for (var task in currentState.tasks) {
        localTasks[task.id] = task;
        latestTasks[task.id] = task;
      }
    }

    //tasksBloc.add(ClearTasksEvent());

    for (var data in dataDB.values) {
      List<String> times;
      int? hour1;
      int? minute1;
      int? hour2;
      int? minute2;

      if (data['task_start_time'] != null) {
        times = data['task_start_time'].split(':');
        hour1 = int.parse(times[0]);
        minute1 = int.parse(times[1]);
      }

      if (data['task_stop_time'] != null) {
        times = data['task_stop_time'].split(':');
        hour2 = int.parse(times[0]);
        minute2 = int.parse(times[1]);
      }

      var taskModel = TaskModel(
        id: data['tasks_id'],
        title: data['task_title'],
        description: data['task_description'],
        startDateTime: (data['task_start_date'] != null)
            ? DateTime.parse(data['task_start_date']).toLocal()
            : null,
        stopDateTime: (data['task_stop_date'] != null)
            ? DateTime.parse(data['task_stop_date']).toLocal()
            : null,
        selectDateTime: (data['task_select_date'] != null)
            ? DateTime.parse(data['task_select_date']).toLocal()
            : null,
        startTime: (hour1 != null && minute1 != null)
            ? TimeOfDay(hour: hour1, minute: minute1)
            : null,
        stopTime: (hour2 != null && minute2 != null)
            ? TimeOfDay(hour: hour2, minute: minute2)
            : null,
        priority: (data['task_priority'] as int).toDouble(),
        reminder: data['task_reminder'],
        lastEdiedDateTime: DateTime.parse(data['last_edit']).toLocal(),
        completed: (data['task_status'] == 0) ? false : true,
      );

      final localTask = localTasks[taskModel.id];

      if (localTask != null) {
        // Both local and DB have this task, compare lastEdiedDateTime
        if (localTask.lastEdiedDateTime != null &&
            taskModel.lastEdiedDateTime != null &&
            localTask.lastEdiedDateTime!
                .isAfter(taskModel.lastEdiedDateTime!)) {
          // Local is newer: update DB
          await sessionManager.updateTaskToDB(localTask);
          latestTasks[taskModel.id] = localTask;
        } else {
          // DB is newer or equal: keep DB version
          latestTasks[taskModel.id] = taskModel;
        }
      } else {
        // Task only exists in DB, add it
        latestTasks[taskModel.id] = taskModel;
      }
    }

    final tasksListDB = latestTasks.values.toList();
    tasksListDB.sort((a, b) {
      if (a.completed != b.completed) {
        return a.completed ? 1 : -1;
      }

      final priCmp = b.getPriorityScore().compareTo(a.getPriorityScore());
      if (priCmp != 0) {
        return priCmp;
      }
      final aDate =
          a.lastEdiedDateTime ?? DateTime.fromMillisecondsSinceEpoch(0);
      final bDate =
          b.lastEdiedDateTime ?? DateTime.fromMillisecondsSinceEpoch(0);

      return bDate.compareTo(aDate);
    });

    tasksBloc.add(SetTasksEvent(tasksListDB, shouldGeneratePlans: true));
  }
}
