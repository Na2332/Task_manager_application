import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:task_manager_app/components/widgets.dart';
import 'package:task_manager_app/local_notification.dart';
import 'package:task_manager_app/tasks/data/local/model/task_model.dart';
import 'package:task_manager_app/utils/font_sizes.dart';
import 'package:task_manager_app/utils/session_manager.dart';
import 'package:task_manager_app/utils/util.dart';

import '../../../components/custom_app_bar.dart';
import '../../../utils/color_palette.dart';
import '../bloc/tasks_bloc.dart';
import '../../../components/build_text_field.dart';

/*
  Need to add variebles: Set Repeat, Set Remainder, Priority
  to task model
*/

class NewTaskScreen extends StatefulWidget {
  const NewTaskScreen({super.key});

  @override
  State<NewTaskScreen> createState() => _NewTaskScreenState();
}

class _NewTaskScreenState extends State<NewTaskScreen> {
  TextEditingController title = TextEditingController();
  TextEditingController description = TextEditingController();

  CalendarFormat _calendarFormat = CalendarFormat.month;
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  DateTime? _rangeStart;
  DateTime? _rangeEnd;
  TimeOfDay? _startTime;
  TimeOfDay? _endTime;
  double? _selectedPriority = 1;
  String _reminder = 'None';
  RangeSelectionMode _rangeSelectionMode = RangeSelectionMode.toggledOff;
  SessionManager sessionManager = SessionManager();
  String? userId;
  String? logInUsername;

  @override
  void initState() {
    _selectedDay = _focusedDay;
    super.initState();
  }

  _onRangeSelected(DateTime? start, DateTime? end, DateTime focusDay) {
    setState(() {
      _selectedDay = null;
      _focusedDay = focusDay;
      _rangeStart = start;
      _rangeEnd = end;
      _rangeSelectionMode = RangeSelectionMode.toggledOn;
    });
  }

  Future<void> _pickStartTime(BuildContext context) async {
    final pickedTime = await showTimePicker(
      context: context,
      initialTime: _startTime ?? TimeOfDay.now(),
    );
    if (pickedTime != null) {
      setState(() {
        _startTime = pickedTime;
      });
    }
  }

  Future<void> _pickEndTime(BuildContext context) async {
    final pickedTime = await showTimePicker(
      context: context,
      initialTime: _endTime ?? TimeOfDay.now(),
    );
    if (pickedTime != null) {
      setState(() {
        _endTime = pickedTime;
      });
    }
  }

  DateTime? combineDateAndTime(DateTime? date, TimeOfDay? time) {
    if (date == null || time == null) {
      return null;
    }
    return DateTime(date.year, date.month, date.day, time.hour, time.minute);
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
        value: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
        ),
        // header
        child: Scaffold(
            backgroundColor: kWhiteColor,
            appBar: const CustomAppBar(
              title: 'Create New Task',
            ),
            body: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => FocusScope.of(context).unfocus(),
                child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: BlocConsumer<TasksBloc, TasksState>(
                        listener: (context, state) {
                      if (state is AddTaskFailure) {
                        ScaffoldMessenger.of(context)
                            .showSnackBar(getSnackBar(state.error, kRed));
                      }
                      if (state is AddTasksSuccess) {
                        if (mounted) {
                          Navigator.pop(context, true);
                        }
                      }
                    }, builder: (context, state) {
                      return ListView(
                        children: [
                          //Calendar
                          TableCalendar(
                            calendarFormat: _calendarFormat,
                            startingDayOfWeek: StartingDayOfWeek.sunday,
                            availableCalendarFormats: const {
                              CalendarFormat.month: 'Month',
                              CalendarFormat.week: 'Week',
                            },
                            rangeSelectionMode: _rangeSelectionMode,
                            focusedDay: _focusedDay,
                            firstDay: DateTime.utc(2000, 1, 1),
                            lastDay: DateTime.utc(2100, 1, 1),
                            onPageChanged: (focusDay) {
                              _focusedDay = focusDay;
                            },
                            selectedDayPredicate: (day) =>
                                isSameDay(_selectedDay, day),
                            rangeStartDay: _rangeStart,
                            rangeEndDay: _rangeEnd,
                            onFormatChanged: (format) {
                              if (_calendarFormat != format) {
                                setState(() {
                                  _calendarFormat = format;
                                });
                              }
                            },
                            onDaySelected: (selectedDay, focusedDay) {
                              if (!isSameDay(_selectedDay, selectedDay)) {
                                setState(() {
                                  _selectedDay = selectedDay;
                                  _focusedDay = focusedDay;
                                  _rangeStart =
                                      null; // Important to clean those
                                  _rangeEnd = null;
                                  _rangeSelectionMode =
                                      RangeSelectionMode.toggledOff;
                                });
                              }
                            },
                            onRangeSelected: _onRangeSelected,
                          ),
                          const SizedBox(height: 20),
                          //Start and End Time
                          Row(
                            children: [
                              Expanded(
                                  child: OutlinedButton(
                                onPressed: () => _pickStartTime(context),
                                child: Text(
                                  _startTime != null
                                      ? 'Start: ${_startTime!.format(context)}'
                                      : 'Select Start Time',
                                  style: TextStyle(color: kPrimaryColor),
                                ),
                              )),
                              const SizedBox(width: 10),
                              Expanded(
                                  child: OutlinedButton(
                                      onPressed: () => _pickEndTime(context),
                                      child: Text(
                                          _endTime != null
                                              ? 'End: ${_endTime!.format(context)}'
                                              : 'Select End Time',
                                          style: TextStyle(
                                              color: kPrimaryColor)))),
                            ],
                          ),
                          const SizedBox(height: 20),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                vertical: 10, horizontal: 20),
                            decoration: BoxDecoration(
                                color: kPrimaryColor.withOpacity(.1),
                                borderRadius:
                                    const BorderRadius.all(Radius.circular(5))),
                            child: (_selectedDay != null)
                                ? buildText(
                                    'Task on ${formatDate(dateTime: _selectedDay.toString())}',
                                    kPrimaryColor,
                                    textSmall,
                                    FontWeight.w400,
                                    TextAlign.start,
                                    TextOverflow.clip)
                                : (_rangeStart != null && _rangeEnd != null)
                                    ? buildText(
                                        'Task starting at ${formatDate(dateTime: _rangeStart.toString())} - ${formatDate(dateTime: _rangeEnd.toString())}',
                                        kPrimaryColor,
                                        textSmall,
                                        FontWeight.w400,
                                        TextAlign.start,
                                        TextOverflow.clip)
                                    : buildText(
                                        'Select a date or date range',
                                        kPrimaryColor,
                                        textSmall,
                                        FontWeight.w400,
                                        TextAlign.start,
                                        TextOverflow.clip),
                          ),
                          const SizedBox(height: 20),

                          //Task Title and Description
                          const SizedBox(height: 20),
                          buildText(
                              'Title',
                              kBlackColor,
                              textMedium,
                              FontWeight.bold,
                              TextAlign.start,
                              TextOverflow.clip),
                          const SizedBox(
                            height: 10,
                          ),
                          BuildTextField(
                              hint: "Task Title",
                              controller: title,
                              inputType: TextInputType.text,
                              fillColor: kWhiteColor,
                              onChange: (value) {}),
                          const SizedBox(
                            height: 20,
                          ),
                          buildText(
                              'Description',
                              kBlackColor,
                              textMedium,
                              FontWeight.bold,
                              TextAlign.start,
                              TextOverflow.clip),
                          const SizedBox(
                            height: 10,
                          ),
                          BuildTextField(
                              hint: "Task Description",
                              controller: description,
                              inputType: TextInputType.multiline,
                              fillColor: kWhiteColor,
                              onChange: (value) {}),
                          const SizedBox(height: 20),
                          // Set remainder section
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              buildText(
                                  'Set Remainder',
                                  kBlackColor,
                                  textMedium,
                                  FontWeight.bold,
                                  TextAlign.start,
                                  TextOverflow.clip),
                              const SizedBox(height: 10),
                              DropdownButtonFormField<String>(
                                value: _reminder,
                                dropdownColor: kWhiteColor,
                                elevation: 2,
                                style: TextStyle(color: kBlackColor),
                                decoration: InputDecoration(
                                    filled: true,
                                    fillColor: kWhiteColor,
                                    border: OutlineInputBorder(
                                        borderRadius: BorderRadius.all(
                                            Radius.circular(5)),
                                        borderSide: BorderSide(
                                          color: kBlackColor.withOpacity(0.2),
                                          width: 1,
                                        )),
                                    enabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.all(
                                            Radius.circular(5)),
                                        borderSide: BorderSide(
                                          color: kBlackColor.withOpacity(0.2),
                                          width: 1,
                                        )),
                                    contentPadding: const EdgeInsets.symmetric(
                                        horizontal: 12, vertical: 8)),
                                items: [
                                  DropdownMenuItem(
                                      value: 'None',
                                      child: Row(
                                        children: [
                                          Icon(Icons.notifications_off,
                                              color: Colors.red),
                                          const SizedBox(width: 10),
                                          Text('None'),
                                        ],
                                      )),
                                  DropdownMenuItem(
                                      value: '1 Hour Before',
                                      child: Row(
                                        children: [
                                          Icon(Icons.notifications,
                                              color: kPrimaryColor),
                                          const SizedBox(width: 10),
                                          Text('1 Hour Before'),
                                        ],
                                      )),
                                  DropdownMenuItem(
                                      value: '2 Hours Before',
                                      child: Row(
                                        children: [
                                          Icon(Icons.notifications,
                                              color: kPrimaryColor),
                                          const SizedBox(width: 10),
                                          Text('2 Hours Before'),
                                        ],
                                      )),
                                  DropdownMenuItem(
                                      value: '3 Hours Before',
                                      child: Row(
                                        children: [
                                          Icon(Icons.notifications,
                                              color: kPrimaryColor),
                                          const SizedBox(width: 10),
                                          Text('3 Hours Before'),
                                        ],
                                      )),
                                  DropdownMenuItem(
                                      value: '1 Day Before',
                                      child: Row(
                                        children: [
                                          Icon(Icons.notifications,
                                              color: kPrimaryColor),
                                          const SizedBox(width: 10),
                                          Text('1 Day Before'),
                                        ],
                                      )),
                                ],
                                onChanged: (value) {
                                  setState(() {
                                    _reminder = value!;
                                  });
                                },
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
                          // Priority Section
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              buildText(
                                  'Priority',
                                  kBlackColor,
                                  textMedium,
                                  FontWeight.bold,
                                  TextAlign.start,
                                  TextOverflow.clip),
                              const SizedBox(height: 10),
                              DropdownButtonFormField<double>(
                                value: _selectedPriority,
                                dropdownColor: kWhiteColor,
                                elevation: 2,
                                style: TextStyle(color: kBlackColor),
                                decoration: InputDecoration(
                                    filled: true,
                                    fillColor: kWhiteColor,
                                    border: OutlineInputBorder(
                                        borderRadius: BorderRadius.all(
                                            Radius.circular(5)),
                                        borderSide: BorderSide(
                                          color: kBlackColor.withOpacity(0.2),
                                          width: 1,
                                        )),
                                    enabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.all(
                                            Radius.circular(5)),
                                        borderSide: BorderSide(
                                          color: kBlackColor.withOpacity(0.2),
                                          width: 1,
                                        )),
                                    contentPadding: const EdgeInsets.symmetric(
                                        horizontal: 12, vertical: 8)),
                                items: [
                                  DropdownMenuItem(
                                      value: 1,
                                      child: Row(
                                        children: [
                                          Icon(Icons.priority_high,
                                              color: Colors.green),
                                          const SizedBox(width: 10),
                                          Text('1 (Low)'),
                                        ],
                                      )),
                                  DropdownMenuItem(
                                      value: 2,
                                      child: Row(
                                        children: [
                                          Icon(Icons.priority_high,
                                              color: Colors.orange),
                                          const SizedBox(width: 10),
                                          Text('2 (Medium)'),
                                        ],
                                      )),
                                  DropdownMenuItem(
                                      value: 3,
                                      child: Row(
                                        children: [
                                          Icon(Icons.priority_high,
                                              color: Colors.red),
                                          const SizedBox(width: 10),
                                          Text('3 (High)'),
                                        ],
                                      )),
                                ],
                                onChanged: (value) {
                                  setState(() {
                                    _selectedPriority = value!;
                                  });
                                },
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
                          // bottom buttons
                          Row(
                            children: [
                              Expanded(
                                child: ElevatedButton(
                                    style: ButtonStyle(
                                      foregroundColor:
                                          MaterialStateProperty.all<Color>(
                                              Colors.white),
                                      backgroundColor:
                                          MaterialStateProperty.all<Color>(
                                              kWhiteColor),
                                      shape: MaterialStateProperty.all<
                                          RoundedRectangleBorder>(
                                        RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                              10), // Adjust the radius as needed
                                        ),
                                      ),
                                    ),
                                    onPressed: () {
                                      Navigator.pop(context);
                                    },
                                    child: Padding(
                                      padding: const EdgeInsets.all(15),
                                      child: buildText(
                                          'Cancel',
                                          kBlackColor,
                                          textMedium,
                                          FontWeight.w600,
                                          TextAlign.center,
                                          TextOverflow.clip),
                                    )),
                              ),
                              const SizedBox(
                                width: 20,
                              ),
                              Expanded(
                                child: ElevatedButton(
                                    style: ButtonStyle(
                                      foregroundColor:
                                          MaterialStateProperty.all<Color>(
                                              Colors.white),
                                      backgroundColor:
                                          MaterialStateProperty.all<Color>(
                                              kPrimaryColor),
                                      shape: MaterialStateProperty.all<
                                          RoundedRectangleBorder>(
                                        RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                              10), // Adjust the radius as needed
                                        ),
                                      ),
                                    ),
                                    onPressed: () async {
                                      //client side validation
                                      //validate title
                                      if (title.text.trim().isEmpty) {
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(getSnackBar(
                                                'Title cannot be empty', kRed));
                                        return;
                                      }
                                      //validate description
                                      if (description.text.trim().isEmpty) {
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(getSnackBar(
                                                'Description cannot be empty.',
                                                kRed));
                                        return;
                                      }
                                      //validate date selection
                                      if (_selectedDay == null &&
                                          (_rangeStart == null ||
                                              _rangeEnd == null)) {
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(getSnackBar(
                                                'Deadline date cannot be empty.',
                                                kRed));
                                        return;
                                      }
                                      //validate date not in past
                                      final now = DateTime.now();
                                      if (_selectedDay != null) {
                                        final selDate = DateTime(
                                            _selectedDay!.year,
                                            _selectedDay!.month,
                                            _selectedDay!.day);
                                        final today = DateTime(
                                            now.year, now.month, now.day);
                                        if (selDate.isBefore(today)) {
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(getSnackBar(
                                                  'Deadline date cannot be in the past.',
                                                  kRed));
                                          return;
                                        }
                                      } else if (_rangeStart != null &&
                                          _rangeEnd != null) {
                                        final start = DateTime(
                                            _rangeStart!.year,
                                            _rangeStart!.month,
                                            _rangeStart!.day);
                                        final end = DateTime(_rangeEnd!.year,
                                            _rangeEnd!.month, _rangeEnd!.day);
                                        final today = DateTime(
                                            now.year, now.month, now.day);
                                        if (start.isBefore(today) ||
                                            end.isBefore(today)) {
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(getSnackBar(
                                                  'Deadline date cannot be in the past.',
                                                  kRed));
                                          return;
                                        }
                                      }
                                      //validate time selection
                                      if (_startTime == null &&
                                          _endTime == null) {
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(getSnackBar(
                                                'Deadline time cannot be in empty.',
                                                kRed));
                                        return;
                                      }
                                      // Show pop up window if there are more than 2 tasks
                                      final tasksState =
                                          context.read<TasksBloc>().state;
                                      int taskModelLength =
                                          (tasksState is FetchTasksSuccess)
                                              ? tasksState.tasks.length
                                              : 0;
                                      bool genPlan = false;

                                      if (taskModelLength >= 1) {
                                        final generateTasks = await showDialog(
                                            context: context,
                                            builder: (context) => AlertDialog(
                                                  title: Text('Generate Plans'),
                                                  content: Text(
                                                    'Do you want the app to generate new plans schedules?',
                                                  ),
                                                  actions: [
                                                    // not generating plans
                                                    TextButton(
                                                        onPressed: () {
                                                          genPlan = false;
                                                          Navigator.of(context)
                                                              .pop(false);
                                                        },
                                                        child:
                                                            const Text('No')),
                                                    // generating plans
                                                    TextButton(
                                                        onPressed: () {
                                                          genPlan = true;
                                                          Navigator.of(context)
                                                              .pop(true);
                                                        },
                                                        child:
                                                            const Text('Yes')),
                                                  ],
                                                ));
                                        genPlan = generateTasks == true;
                                        debugPrint(
                                            'User chose to generate plans: $genPlan');
                                      }

                                      final String taskId = DateTime.now()
                                          .millisecondsSinceEpoch
                                          .toString();

                                      var taskModel = TaskModel(
                                        id: taskId,
                                        title: title.text,
                                        description: description.text,
                                        startDateTime: _rangeStart,
                                        stopDateTime: _rangeEnd,
                                        selectDateTime: _selectedDay,
                                        startTime: _startTime,
                                        stopTime: _endTime,
                                        priority: _selectedPriority ?? 1.0,
                                        reminder: _reminder,
                                        lastEdiedDateTime: DateTime.now(),
                                        completed: false,
                                      );

                                      context.read<TasksBloc>().add(
                                          AddNewTaskEvent(
                                              taskModel: taskModel,
                                              generatePlans: genPlan));

                                      // schedule notifications
                                      DateTime notificationDate =
                                          taskModel.selectDateTime ??
                                              taskModel.startDateTime ??
                                              DateTime.now();
                                      DateTime? notificationDateEnd =
                                          taskModel.stopDateTime;
                                      TimeOfDay notificationTime =
                                          taskModel.startTime ??
                                              taskModel.stopTime ??
                                              TimeOfDay.now();

                                      if (taskModel.reminder != 'None') {
                                        if (taskModel.reminder ==
                                            '1 Hour Before') {
                                          notificationTime = substractTime(
                                              notificationTime,
                                              hour: 1);
                                        } else if (taskModel.reminder ==
                                            '2 Hours Before') {
                                          notificationTime = substractTime(
                                              notificationTime,
                                              hour: 2);
                                        } else if (taskModel.reminder ==
                                            '3 Hours Before') {
                                          notificationTime = substractTime(
                                              notificationTime,
                                              hour: 3);
                                        } else if (taskModel.reminder ==
                                            '1 Day Before') {
                                          notificationDate =
                                              notificationDate.subtract(
                                                  const Duration(days: 1));
                                        }
                                      }

                                      await LocalNotificationService()
                                          .scheduledNotification(
                                        notificationDate,
                                        notificationTime,
                                        taskModel.title,
                                        taskModel.description,
                                      );
                                      if (notificationDateEnd != null) {
                                        await LocalNotificationService()
                                            .scheduledNotification(
                                          notificationDateEnd,
                                          notificationTime,
                                          taskModel.title,
                                          taskModel.description,
                                        );
                                      }

                                      // Add task to db if log in
                                      try {
                                        if (await sessionManager
                                                .getLoginStatus() ==
                                            true) {
                                          logInUsername = await sessionManager
                                              .getUsername();
                                          userId = await sessionManager
                                              .fetchUId(logInUsername);
                                          if (userId != null) {
                                            await sessionManager.addItem(
                                                taskModel, userId);
                                            debugPrint(
                                                'Task added to remote db');
                                          }
                                        }
                                      } on Exception catch (e) {
                                        // TO DO
                                        debugPrint(
                                            'Error adding task to remote db: $e');
                                      }

                                      if (mounted) {
                                        //Navigator.pop(context, true);
                                        debugPrint(
                                            'New task added: $taskModel');
                                      }
                                    },
                                    child: Padding(
                                      padding: const EdgeInsets.all(15),
                                      child: buildText(
                                          'Save',
                                          kWhiteColor,
                                          textMedium,
                                          FontWeight.w600,
                                          TextAlign.center,
                                          TextOverflow.clip),
                                    )),
                              ),
                            ],
                          )
                        ],
                      );
                    })))));
  }
}
