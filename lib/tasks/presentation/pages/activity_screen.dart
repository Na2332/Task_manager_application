import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:task_manager_app/components/custom_app_bar.dart';
import 'package:task_manager_app/components/widgets.dart';
import 'package:task_manager_app/tasks/data/local/model/task_model.dart';
import 'package:task_manager_app/tasks/presentation/bloc/tasks_bloc.dart';
import 'package:task_manager_app/tasks/presentation/pages/login_screen.dart';
import 'package:task_manager_app/utils/color_palette.dart';
import 'package:task_manager_app/utils/font_sizes.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:task_manager_app/utils/session_manager.dart';
import 'package:task_manager_app/utils/util.dart';

class ActivityScreen extends StatefulWidget {
  const ActivityScreen({Key? key}) : super(key: key);

  @override
  State<ActivityScreen> createState() => _ActivityScreenState();
}

class _ActivityScreenState extends State<ActivityScreen> {
  List<TaskModel> tasksList = [];
  List<DateTime> datesLabel = List.generate(DateUtils.getDaysInMonth(2025, 8),
      (index) => DateTime(2025, 8, index + 1));

  //dummy data
  Map<int, int> valueOfDay = {1: 10, 2: 3, 5: 1, 8: 9, 30: 6};
  SessionManager sessionManager = SessionManager();

  @override
  void initState() {
    //TODO: implement initState
    context.read<TasksBloc>().add(FetchTaskEvent());
    super.initState();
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
            padding: const EdgeInsets.all(20),
            child: BlocConsumer<TasksBloc, TasksState>(
              listener: (context, state) {
                if (state is LoadTaskFailure) {
                  ScaffoldMessenger.of(context)
                      .showSnackBar(getSnackBar(state.error, kRed));
                }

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

                // chart area
                return SingleChildScrollView(
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(20),
                        child: buildText(
                          'Upcoming Tasks',
                          kBlackColor,
                          textExtraLarge,
                          FontWeight.w800,
                          TextAlign.center,
                          TextOverflow.clip,
                        ),
                      ),
                      Row(
                        children: [
                          buildText(
                            'Numbers of Tasks',
                            kBlackColor,
                            textMedium,
                            FontWeight.w600,
                            TextAlign.left,
                            TextOverflow.clip,
                          )
                        ],
                      ),
                      SizedBox(height: 10),
                      Padding(
                        padding: const EdgeInsets.all(15),
                        child: SizedBox(
                          height: 200,
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            padding:
                                EdgeInsets.only(top: 10, left: 20, right: 20),
                            child: SizedBox(
                              width: generateBarGroup(
                                          DateTime(2025, 8), valueOfDay)
                                      .length *
                                  15,
                              child: BarChart(
                                BarChartData(
                                  alignment: BarChartAlignment.spaceEvenly,
                                  titlesData: FlTitlesData(
                                    rightTitles: AxisTitles(
                                      sideTitles: SideTitles(
                                        showTitles: false,
                                      ),
                                    ),
                                    topTitles: AxisTitles(
                                      sideTitles: SideTitles(
                                        showTitles: false,
                                      ),
                                    ),
                                    bottomTitles: AxisTitles(
                                        sideTitles: SideTitles(
                                      showTitles: true,
                                      getTitlesWidget: (value, meta) {
                                        // find task day
                                        final day = value.toInt();
                                        final tasksDate = tasksList.where((t) {
                                          final tDate = t.selectDateTime ??
                                              t.stopDateTime;
                                          return tDate != null &&
                                              tDate.day == day;
                                        }).toList();

                                        final dateLabel = tasksDate.isNotEmpty
                                            ? DateFormat('dd MMM yyyy').format(
                                                tasksDate
                                                        .first.selectDateTime ??
                                                    tasksDate
                                                        .first.stopDateTime!)
                                            : day.toString();

                                        return Transform.rotate(
                                          angle: 0.2,
                                          child: Text(
                                            dateLabel,
                                            style: TextStyle(fontSize: 15),
                                          ),
                                        );
                                      },
                                      reservedSize: 30,
                                    )),
                                  ),
                                  gridData: FlGridData(
                                    drawVerticalLine: false,
                                  ),
                                  maxY: 5,
                                  borderData: FlBorderData(
                                    border: const Border(
                                      top: BorderSide.none,
                                      right: BorderSide.none,
                                      left: BorderSide(width: 1),
                                      bottom: BorderSide(width: 1),
                                    ),
                                  ),
                                  groupsSpace: 10,

                                  //add bar
                                  barGroups:
                                      _buildBarGroups(context, tasksList),
                                  //generateBarGroup(DateTime(2025, 8), valueOfDay),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 20),
                        child: buildText(
                          'Date',
                          kBlackColor,
                          textMedium,
                          FontWeight.w600,
                          TextAlign.center,
                          TextOverflow.clip,
                        ),
                      ),
                      Divider(
                        color: kGrey2,
                      ),

                      // show task detail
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
                            if (tasksList.isNotEmpty || state.isSearching) {
                              return ListView.separated(
                                shrinkWrap: true,
                                itemBuilder: (context, index) {
                                  return ListTile(
                                    title: (tasksList[index].completed == true)
                                        ? buildText(
                                            '${tasksList[index].title} (Completed)',
                                            kGrey2,
                                            textExtraLarge,
                                            FontWeight.w600,
                                            TextAlign.left,
                                            TextOverflow.clip,
                                          )
                                        : buildText(
                                            tasksList[index].title,
                                            kBlackColor,
                                            textExtraLarge,
                                            FontWeight.w600,
                                            TextAlign.left,
                                            TextOverflow.clip,
                                          ),
                                    subtitle: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        (tasksList[index].completed == true)
                                            ? buildText(
                                                tasksList[index].description,
                                                kGrey2,
                                                textMedium,
                                                FontWeight.w300,
                                                TextAlign.left,
                                                TextOverflow.clip,
                                              )
                                            : buildText(
                                                tasksList[index].description,
                                                kBlackColor,
                                                textMedium,
                                                FontWeight.w300,
                                                TextAlign.left,
                                                TextOverflow.clip,
                                              ),
                                        (tasksList[index].completed == true)
                                            ? buildText(
                                                tasksList[index]
                                                            .selectDateTime !=
                                                        null
                                                    ? '| Deadline at ${tasksList[index].selectDateTime.toString().split(' ')[0]}'
                                                    : '| Deadline at ${tasksList[index].stopDateTime.toString().split(' ')[0]}',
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
                                                    ? '| Deadline at ${tasksList[index].selectDateTime.toString().split(' ')[0]}'
                                                    : '| Deadline at ${tasksList[index].stopDateTime.toString().split(' ')[0]}',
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
                                    (BuildContext context, int index) {
                                  return const Divider(
                                    color: kGrey2,
                                  );
                                },
                                itemCount: tasksList.length,
                              );
                            }
                          }
                          return Column();
                        },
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

List<BarChartGroupData> generateBarGroup(
    DateTime targetMonth, Map<int, int> valueOfDay) {
  int dayInMonth =
      DateUtils.getDaysInMonth(targetMonth.year, targetMonth.month);

  return List.generate(
    dayInMonth,
    (index) {
      final day = index + 1;
      final value = valueOfDay[day] ?? 0;

      return BarChartGroupData(x: day, barRods: [
        BarChartRodData(
          toY: value.toDouble(),
          color: kPrimaryColor,
          width: 12,
          borderRadius: BorderRadius.circular(4),
        )
      ]);
    },
  );
}

class CalenderTask {
  final DateTime date;
  final String title;

  CalenderTask({required this.date, required this.title});
}

List<BarChartGroupData> _buildBarGroups(
    BuildContext context, List<TaskModel> tasksList) {
  final Map<DateTime, int> tasksCount = {};

  for (final task in tasksList) {
    // count only incomplete tasks
    if (task.completed == true) continue;

    DateTime? dateIs;
    if (task.selectDateTime != null) {
      dateIs = DateTime(
        task.selectDateTime!.year,
        task.selectDateTime!.month,
        task.selectDateTime!.day,
      );
    } else if (task.stopDateTime != null) {
      dateIs = DateTime(
        task.stopDateTime!.year,
        task.stopDateTime!.month,
        task.stopDateTime!.day,
      );
    } else {
      // no date to count -> skip
      continue;
    }

    tasksCount.update(dateIs, (value) => value + 1, ifAbsent: () => 1);
  }

  final entries = tasksCount.entries.toList()
    ..sort((a, b) => a.key.compareTo(b.key));

  return entries.map((entry) {
    final x = entry.key.day;
    final y = entry.value.toDouble();

    return BarChartGroupData(x: x, barRods: [
      BarChartRodData(
        toY: y,
        color: y == 0 ? Colors.grey[300]! : thirdColor,
        width: 25,
        borderRadius: BorderRadius.circular(2),
      )
    ]);
  }).toList();
}
