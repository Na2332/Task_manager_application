import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:task_manager_app/tasks/data/local/model/task_model.dart';
import 'package:task_manager_app/tasks/presentation/bloc/tasks_bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:task_manager_app/tasks/presentation/pages/login_screen.dart';

import 'package:task_manager_app/utils/color_palette.dart';

import 'package:task_manager_app/components/widgets.dart';
import 'package:task_manager_app/components/custom_app_bar.dart';
import 'package:task_manager_app/utils/font_sizes.dart';
import 'package:task_manager_app/utils/session_manager.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  bool _pageMode = true; // true for calendar, false for timeline
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  CalendarFormat _calendarFormat = CalendarFormat.month;
  List<TaskModel> tasksList = [];
  SessionManager sessionManager = SessionManager();
  List<Color> tilesColors = [
    Color(0xFFE9967A), // overdue color2
    Color(0xFFc8a2c8), // incomplete color
  ];

  @override
  void initState() {
    context.read<TasksBloc>().add(FetchTaskEvent());
    super.initState();
  }

  bool hasTaskToday(DateTime day) {
    final dateWithTask =
        DateTime(day.toLocal().year, day.toLocal().month, day.toLocal().day);
    return tasksList.any((task) {
      final date = getDeadlineDate(task)?.toLocal();
      if (date == null) {
        return false;
      }

      final today = DateTime(date.year, date.month, date.day);
      return today == dateWithTask;
    });
  }

  void sortListTimeOfDayAsce(List<TaskModel> tasks) {
    tasks.sort((a, b) {
      final aTime = a.startTime ?? a.stopTime;
      final bTime = b.startTime ?? b.stopTime;
      return aTime!.compareTo(bTime!);
    });
  }

  String getTimeText(TaskModel task) {
    final hour = task.startTime?.hour ?? task.stopTime?.hour;

    if (hour != null) {
      return hour.toString().padLeft(2, '0');
    } else {
      return '--';
    }
  }

  bool isSameHour(TaskModel task1, TaskModel task2) {
    final time1 = task1.startTime ?? task1.stopTime;
    final time2 = task2.startTime ?? task2.stopTime;

    if (time1 != null && time2 != null) {
      return time1.hour == time2.hour;
    } else {
      return false;
    }
  }

  DateTime? getDeadlineDate(TaskModel task) {
    return task.selectDateTime ?? task.stopDateTime ?? task.startDateTime;
  }

  String formattedDeadlineDate(TaskModel task) {
    final deadlineDate = getDeadlineDate(task);
    if (deadlineDate == null) {
      return 'No Deadline';
    }

    return DateFormat.yMMMMd().format(deadlineDate.toLocal());
  }

  String formattedDeadlineTime(TaskModel task) {
    final deadlineTime = task.stopTime ?? task.startTime;

    if (deadlineTime == null) {
      return 'No Deadline Time';
    }

    final hours = deadlineTime.hour.toString().padLeft(2, '0');
    final minutes = deadlineTime.minute.toString().padLeft(2, '0');

    return '$hours:$minutes';
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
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
                  final logInUser = dbData['logInUser'] as String? ?? 'Offline';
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
        body: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => FocusScope.of(context).unfocus(),
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: BlocConsumer<TasksBloc, TasksState>(
              listener: (context, state) {
                if (state is FetchTasksSuccess) {
                  setState(() {
                    tasksList = List<TaskModel>.from(state.tasks);
                  });
                }
              },
              builder: (BuildContext context, TasksState state) {
                if (state is TasksLoading) {
                  return const Center(
                    child: CupertinoActivityIndicator(),
                  );
                }

                List<TaskModel> tasksToday = tasksList.where((t) {
                  final date2check = getDeadlineDate(t)?.toLocal();
                  return date2check != null &&
                      isSameDay(date2check, _focusedDay.toLocal());
                }).toList();
                sortListTimeOfDayAsce(tasksToday);

                return Padding(
                  padding: const EdgeInsets.all(20),
                  child: ListView(
                    children: [
                      // Top Nav bar
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          // true for calendar, false for timeline
                          OutlinedButton(
                              // Calendar Button
                              onPressed: () {
                                if (_pageMode == false) {
                                  setState(() {
                                    _pageMode = true;
                                  });
                                }
                              },
                              style: ButtonStyle(
                                foregroundColor: _pageMode
                                    ? MaterialStateProperty.all<Color>(
                                        kPrimaryColor)
                                    : MaterialStateProperty.all<Color>(
                                        kWhiteColor),
                                backgroundColor: _pageMode
                                    ? MaterialStateProperty.all<Color>(
                                        kPrimaryColor)
                                    : MaterialStateProperty.all<Color>(
                                        kWhiteColor),
                                shape: MaterialStateProperty.all<
                                    RoundedRectangleBorder>(
                                  RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(
                                        50), // Adjust the radius as needed
                                  ),
                                ),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(15),
                                child: buildText(
                                    'Calendar',
                                    _pageMode ? kWhiteColor : kBlackColor,
                                    textExtraLarge,
                                    FontWeight.bold,
                                    TextAlign.center,
                                    TextOverflow.clip),
                              )),
                          OutlinedButton(
                              // Timeline Button
                              onPressed: () {
                                if (_pageMode == true) {
                                  setState(() {
                                    _pageMode = false;
                                  });
                                }
                              },
                              style: ButtonStyle(
                                foregroundColor: _pageMode
                                    ? MaterialStateProperty.all<Color>(
                                        kWhiteColor)
                                    : MaterialStateProperty.all<Color>(
                                        kPrimaryColor),
                                backgroundColor: _pageMode
                                    ? MaterialStateProperty.all<Color>(
                                        kWhiteColor)
                                    : MaterialStateProperty.all<Color>(
                                        kPrimaryColor),
                                shape: MaterialStateProperty.all<
                                    RoundedRectangleBorder>(
                                  RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(
                                        50), // Adjust the radius as needed
                                  ),
                                ),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(15),
                                child: buildText(
                                    'Timeline',
                                    _pageMode ? kBlackColor : kWhiteColor,
                                    textExtraLarge,
                                    FontWeight.bold,
                                    TextAlign.center,
                                    TextOverflow.clip),
                              )),
                        ],
                      ),
                      const SizedBox(height: 20),
                      // Calendar & Timeline body
                      _pageMode
                          // Calendar View
                          ? Column(
                              children: [
                                Container(
                                  decoration: BoxDecoration(
                                    color: kPrimaryColor.withOpacity(0.8),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                      vertical: 8, horizontal: 12),
                                  child: Row(
                                    // Custom header
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      IconButton(
                                          onPressed: () {
                                            //Go previous month
                                            setState(() {
                                              _focusedDay = DateTime(
                                                _focusedDay.year,
                                                _focusedDay.month - 1,
                                              );
                                            });
                                          },
                                          icon: Icon(
                                            Icons.chevron_left,
                                            size: 27,
                                            color: kWhiteColor,
                                            weight: 500,
                                          )),
                                      buildText(
                                        DateFormat.yMMMM().format(
                                            _focusedDay), // Show current month/year
                                        kWhiteColor,
                                        textMedium,
                                        FontWeight.bold,
                                        TextAlign.center,
                                        TextOverflow.clip,
                                      ),
                                      IconButton(
                                          onPressed: () {
                                            // Go to next month
                                            setState(() {
                                              _focusedDay = DateTime(
                                                _focusedDay.year,
                                                _focusedDay.month + 1,
                                              );
                                            });
                                          },
                                          icon: Icon(
                                            Icons.chevron_right,
                                            size: 27,
                                            color: kWhiteColor,
                                            weight: 500,
                                          )),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 20),
                                // Table Calendar
                                TableCalendar(
                                  headerVisible: false,
                                  calendarStyle: CalendarStyle(
                                    todayDecoration: BoxDecoration(
                                      color: kPrimaryColor.withOpacity(0.45),
                                      shape: BoxShape.circle,
                                    ),
                                    selectedDecoration: BoxDecoration(
                                      color: thirdColor,
                                      shape: BoxShape.circle,
                                    ),
                                    selectedTextStyle: TextStyle(
                                      color: kWhiteColor,
                                    ),
                                  ),
                                  calendarFormat: _calendarFormat,
                                  startingDayOfWeek: StartingDayOfWeek.sunday,
                                  availableCalendarFormats: const {
                                    CalendarFormat.month: 'Month',
                                    CalendarFormat.week: 'Week',
                                  },
                                  focusedDay: _focusedDay,
                                  firstDay: DateTime.utc(2023, 1, 1),
                                  lastDay: DateTime.utc(2030, 1, 1),
                                  onPageChanged: (focusDay) {
                                    _focusedDay = focusDay;
                                  },
                                  onDaySelected: (selectedDay, focusedDay) {
                                    setState(() {
                                      _selectedDay = selectedDay;
                                      _focusedDay = focusedDay;
                                    });
                                  },
                                  selectedDayPredicate: (day) => isSameDay(
                                      _selectedDay, day), // No selection logic
                                  rangeStartDay: null, // update as needed
                                  rangeEndDay: null, // update as needed
                                  onFormatChanged: (format) {
                                    setState(() {
                                      _calendarFormat = format;
                                    });
                                  },
                                  // mark id display marked
                                  eventLoader: (day) {
                                    return tasksList.any((tasksList) {
                                      final deadlineDate =
                                          getDeadlineDate(tasksList);
                                      return deadlineDate != null &&
                                          isSameDay(
                                              deadlineDate.toLocal(), day);
                                    })
                                        ? ['Marked']
                                        : [];
                                  },
                                  calendarBuilders: CalendarBuilders(
                                    markerBuilder: (context, date, tasksList) {
                                      if (tasksList.isNotEmpty) {
                                        return Positioned(
                                          bottom: 0,
                                          child: Container(
                                            padding: EdgeInsets.all(0),
                                            width: 5,
                                            height: 5,
                                            decoration: const BoxDecoration(
                                                shape: BoxShape.circle,
                                                color: Colors.red),
                                          ),
                                        );
                                      }
                                      return const SizedBox.shrink();
                                    },
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Divider(
                                  color: kGrey1,
                                  thickness: 0.5,
                                ),
                                //Show event of selected day
                                Column(
                                  children: [
                                    Builder(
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
                                          if (tasksList.isNotEmpty ||
                                              state.isSearching) {
                                            return ListView.separated(
                                              shrinkWrap: true,
                                              itemCount: tasksList.length,
                                              itemBuilder: (context, index) {
                                                return ListTile(
                                                  title: tasksList[index]
                                                              .completed ==
                                                          true
                                                      ? buildText(
                                                          '${tasksList[index].title} (Completed)',
                                                          kGrey2,
                                                          textExtraLarge,
                                                          FontWeight.w600,
                                                          TextAlign.left,
                                                          TextOverflow.clip,
                                                        )
                                                      : buildText(
                                                          tasksList[index]
                                                              .title,
                                                          kBlackColor,
                                                          textExtraLarge,
                                                          FontWeight.w600,
                                                          TextAlign.left,
                                                          TextOverflow.clip,
                                                        ),
                                                  subtitle: Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    children: [
                                                      tasksList[index]
                                                                  .completed ==
                                                              true
                                                          ? buildText(
                                                              ' ${tasksList[index].description}',
                                                              kGrey2,
                                                              textMedium,
                                                              FontWeight.w300,
                                                              TextAlign.left,
                                                              TextOverflow.clip,
                                                            )
                                                          : buildText(
                                                              ' ${tasksList[index].description}',
                                                              kBlackColor,
                                                              textMedium,
                                                              FontWeight.w300,
                                                              TextAlign.left,
                                                              TextOverflow.clip,
                                                            ),
                                                      tasksList[index]
                                                                  .completed ==
                                                              true
                                                          ? buildText(
                                                              tasksList[index]
                                                                          .selectDateTime !=
                                                                      null
                                                                  ? '| Deadline at ${formattedDeadlineDate(tasksList[index])}'
                                                                  : '| Deadline at ${formattedDeadlineDate(tasksList[index])}',
                                                              kGrey2,
                                                              textMedium,
                                                              FontWeight.w300,
                                                              TextAlign.left,
                                                              TextOverflow.clip,
                                                            )
                                                          : buildText(
                                                              tasksList[index]
                                                                          .selectDateTime !=
                                                                      null
                                                                  ? ' | Deadline at ${formattedDeadlineDate(tasksList[index])}'
                                                                  : ' | Deadline at ${formattedDeadlineDate(tasksList[index])}',
                                                              kGrey1,
                                                              textMedium,
                                                              FontWeight.w300,
                                                              TextAlign.left,
                                                              TextOverflow.clip,
                                                            ),
                                                    ],
                                                  ),
                                                );
                                              },
                                              separatorBuilder:
                                                  (BuildContext context,
                                                      int index) {
                                                return const Divider(
                                                  color: kGrey2,
                                                );
                                              },
                                            );
                                          }
                                          return Column();
                                        }
                                        return Column();
                                      },
                                    ),
                                  ],
                                )
                              ],
                            )
                          // Timeline View
                          : Column(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                //Timeline Header (Show month & year)
                                Container(
                                  decoration: BoxDecoration(
                                    color: kPrimaryColor.withOpacity(0.8),
                                    borderRadius:
                                        BorderRadius.all(Radius.circular(10)),
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                      vertical: 8, horizontal: 12),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      IconButton(
                                          onPressed: () {
                                            //Go previous month
                                            setState(() {
                                              _focusedDay = DateTime(
                                                _focusedDay.year,
                                                _focusedDay.month - 1,
                                              );
                                            });
                                          },
                                          icon: Icon(
                                            Icons.chevron_left,
                                            size: 27,
                                            color: kWhiteColor,
                                            weight: 500,
                                          )),
                                      buildText(
                                        DateFormat.yMMMM().format(
                                            _focusedDay), // Show current month/year
                                        kWhiteColor,
                                        textMedium,
                                        FontWeight.bold,
                                        TextAlign.center,
                                        TextOverflow.clip,
                                      ),
                                      IconButton(
                                          onPressed: () {
                                            //Go next month
                                            setState(() {
                                              _focusedDay = DateTime(
                                                _focusedDay.year,
                                                _focusedDay.month + 1,
                                              );
                                            });
                                          },
                                          icon: Icon(
                                            Icons.chevron_right,
                                            size: 27,
                                            color: kWhiteColor,
                                            weight: 500,
                                          )),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 20),
                                // Timeline Header (show today's date)
                                SingleChildScrollView(
                                  scrollDirection: Axis.horizontal,
                                  child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: List.generate(5, (index) {
                                        // Show 3 days before and after focusedDay
                                        final date = _focusedDay
                                            .add(Duration(days: index - 2));
                                        final isSelected = date.day ==
                                                _focusedDay.day &&
                                            date.month == _focusedDay.month &&
                                            date.year == _focusedDay.year;
                                        return GestureDetector(
                                          onTap: () {
                                            setState(() {
                                              _focusedDay = date;
                                            });
                                          },
                                          child: Container(
                                            width: 65,
                                            height: 70,
                                            margin: const EdgeInsets.symmetric(
                                                horizontal: 4),
                                            padding: const EdgeInsets.symmetric(
                                                vertical: 8, horizontal: 12),
                                            decoration: BoxDecoration(
                                              color: isSelected
                                                  ? kPrimaryColor
                                                  : kGrey1,
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                              border: Border.all(
                                                  color: kPrimaryColor
                                                      .withOpacity(0.3)),
                                            ),
                                            child: Column(
                                              children: [
                                                Text(
                                                  DateFormat.E().format(date),
                                                  style: TextStyle(
                                                    color: isSelected
                                                        ? kWhiteColor
                                                        : kPrimaryColor,
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: 16,
                                                  ),
                                                ),
                                                Text(
                                                  date.day.toString(),
                                                  style: TextStyle(
                                                    color: isSelected
                                                        ? kWhiteColor
                                                        : kPrimaryColor,
                                                    fontWeight: FontWeight.w600,
                                                    fontSize: 14,
                                                  ),
                                                )
                                              ],
                                            ),
                                          ),
                                        );
                                      })),
                                ),
                                const SizedBox(height: 20),
                                Row(
                                  children: [
                                    Icon(
                                      Icons.calendar_today,
                                      color: kPrimaryColor,
                                      size: 22,
                                    ),
                                    const SizedBox(width: 10),
                                    buildText(
                                      DateFormat('dd MMMM yyyy')
                                          .format(_focusedDay),
                                      kPrimaryColor,
                                      textMedium,
                                      FontWeight.bold,
                                      TextAlign.left,
                                      TextOverflow.clip,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                const Divider(color: kGrey2),
                                const SizedBox(height: 10),
                                Align(
                                  alignment: Alignment.centerLeft,
                                  child: buildText(
                                    'Today\'s Tasks',
                                    kBlackColor,
                                    textExtraLarge,
                                    FontWeight.w800,
                                    TextAlign.left,
                                    TextOverflow.clip,
                                  ),
                                ),
                                const SizedBox(height: 20),
                                // Timeline Body
                                (tasksToday.isNotEmpty)
                                    ? SizedBox(
                                        height: 600,
                                        child: Column(
                                          children: [
                                            // <***>
                                            Row(
                                              children: [
                                                Padding(
                                                  padding: const EdgeInsets
                                                      .symmetric(horizontal: 8),
                                                  child: buildText(
                                                    '${getTimeText(tasksToday[0])}:00',
                                                    kBlackColor
                                                        .withOpacity(0.7),
                                                    textExtraLarge,
                                                    FontWeight.w700,
                                                    TextAlign.left,
                                                    TextOverflow.clip,
                                                  ),
                                                ),
                                                Expanded(
                                                  child: Divider(
                                                    color: kGrey2,
                                                  ),
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 10),
                                            Expanded(
                                              flex: 3,
                                              child: ListView.separated(
                                                  shrinkWrap: true,
                                                  itemCount: tasksToday.length,
                                                  separatorBuilder:
                                                      (context, index) {
                                                    if (index <
                                                        tasksToday.length - 1) {
                                                      final next =
                                                          tasksToday[index + 1];
                                                      final nextTIme =
                                                          '${getTimeText(next)}:00';
                                                      return Padding(
                                                        padding:
                                                            const EdgeInsets
                                                                .symmetric(
                                                                vertical: 10),
                                                        child: Row(
                                                          children: [
                                                            Padding(
                                                              padding:
                                                                  const EdgeInsets
                                                                      .symmetric(
                                                                      horizontal:
                                                                          8),
                                                              child: buildText(
                                                                isSameHour(
                                                                        tasksToday[
                                                                            index],
                                                                        next)
                                                                    ? ''
                                                                    : nextTIme,
                                                                kBlackColor
                                                                    .withOpacity(
                                                                        0.7),
                                                                textExtraLarge,
                                                                FontWeight.w700,
                                                                TextAlign.left,
                                                                TextOverflow
                                                                    .clip,
                                                              ),
                                                            ),
                                                            Expanded(
                                                              child: Divider(
                                                                color: kGrey2,
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                      );
                                                    }
                                                    return SizedBox.shrink();
                                                  },
                                                  itemBuilder:
                                                      (context, index) {
                                                    return ListTile(
                                                      shape:
                                                          RoundedRectangleBorder(
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(10),
                                                      ),
                                                      tileColor: (tasksToday[
                                                                      index]
                                                                  .completed ==
                                                              true)
                                                          ? Color(0xFF50c878)
                                                          : DateTime.now().isAfter(
                                                                  getDeadlineDate(
                                                                      tasksToday[
                                                                          index])!)
                                                              ? tilesColors[0]
                                                              : tilesColors[1],
                                                      contentPadding:
                                                          const EdgeInsets
                                                              .symmetric(
                                                              horizontal: 16,
                                                              vertical: 5),
                                                      title: buildText(
                                                        tasksToday[index]
                                                                    .completed ==
                                                                true
                                                            ? '${tasksToday[index].title} (Completed)'
                                                            : DateTime.now().isAfter(
                                                                    getDeadlineDate(
                                                                        tasksToday[
                                                                            index])!)
                                                                ? '${tasksToday[index].title} (Overdue)'
                                                                : tasksToday[
                                                                        index]
                                                                    .title,
                                                        (tasksList[index]
                                                                    .completed ==
                                                                true)
                                                            ? kGrey2
                                                            : kBlackColor,
                                                        textExtraLarge,
                                                        FontWeight.w600,
                                                        TextAlign.left,
                                                        TextOverflow.clip,
                                                      ),
                                                      subtitle: Column(
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .start,
                                                        children: [
                                                          buildText(
                                                            ' ${tasksToday[index].description}',
                                                            kBlackColor,
                                                            textMedium,
                                                            FontWeight.w300,
                                                            TextAlign.left,
                                                            TextOverflow.clip,
                                                          ),
                                                          buildText(
                                                            tasksToday[index]
                                                                        .completed ==
                                                                    false
                                                                ? ' | Until ${formattedDeadlineTime(tasksToday[index])}'
                                                                : ' ',
                                                            kBlackColor,
                                                            textMedium,
                                                            FontWeight.w300,
                                                            TextAlign.left,
                                                            TextOverflow.clip,
                                                          ),
                                                        ],
                                                      ),
                                                    );
                                                  }),
                                            ),
                                          ],
                                        ),
                                      )
                                    : Center(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.center,
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            const SizedBox(height: 10),
                                            Icon(
                                              Icons.check_circle,
                                              color:
                                                  Colors.green.withOpacity(0.7),
                                              size: 180,
                                            ),
                                            const SizedBox(height: 10),
                                            buildText(
                                              'You have no tasks Today!',
                                              kBlackColor,
                                              textBold,
                                              FontWeight.w600,
                                              TextAlign.center,
                                              TextOverflow.clip,
                                            ),
                                          ],
                                        ),
                                      ),
                                // <***>
                                /* SizedBox(
                                  height: 600,
                                  child: ListView.builder(
                                    itemCount: 24,
                                    itemBuilder: (context, index) {
                                      final hour = index;
                                      List<TaskModel> tasksThisHour =
                                          tasksList.where((t) {
                                        final date2Show =
                                            t.selectDateTime ?? t.startDateTime;
                                        final time2Show =
                                            t.startTime ?? t.stopTime;
                                        final dateTime2Show = DateTime(
                                            date2Show!.year,
                                            date2Show.month,
                                            date2Show.day,
                                            time2Show!.hour,
                                            time2Show.minute);
                                        return dateTime2Show.year ==
                                                _focusedDay.year &&
                                            dateTime2Show.month ==
                                                _focusedDay.month &&
                                            dateTime2Show.day ==
                                                _focusedDay.day &&
                                            dateTime2Show.hour == hour;
                                      }).toList();

                                      return Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          SizedBox(
                                            width: 60,
                                            child: Text(
                                              '${hour.toString().padLeft(2, '0')}:00',
                                              style: TextStyle(
                                                color: kGrey1,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                          Expanded(
                                            child: Container(
                                              margin:
                                                  const EdgeInsets.symmetric(
                                                      vertical: 4),
                                              padding: const EdgeInsets.all(8),
                                              decoration: BoxDecoration(
                                                color: tasksThisHour.isEmpty
                                                    ? kWhiteColor
                                                    : thirdColor,
                                                border: Border(
                                                  left: BorderSide(
                                                      color: kPrimaryColor,
                                                      width: 2),
                                                ),
                                              ),
                                              // Display tasks for this day
                                              child: tasksThisHour.isEmpty
                                                  ? Text(
                                                      ' ',
                                                      style: TextStyle(
                                                        fontSize: 16,
                                                      ),
                                                    )
                                                  : Column(
                                                      children: tasksThisHour
                                                          .map((task) => Text(
                                                                task.title,
                                                                style:
                                                                    TextStyle(
                                                                  color:
                                                                      kWhiteColor,
                                                                  fontSize: 16,
                                                                ),
                                                              ))
                                                          .toList(),
                                                    ),
                                            ),
                                          ),
                                        ],
                                      );
                                    },
                                  ),
                                )
                               */
                              ],
                            ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      )),
    );
  }
}
