import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:task_manager_app/utils/session_manager.dart';
import '../../../components/widgets.dart';
import '../../../routes/pages.dart';
import '../../../utils/color_palette.dart';
import '../../../utils/font_sizes.dart';
import '../../../utils/util.dart';
import '../../data/local/model/task_model.dart';
import '../bloc/tasks_bloc.dart';

class TaskItemView extends StatefulWidget {
  final TaskModel taskModel;
  final int index;
  

  const TaskItemView({super.key, required this.taskModel, required this.index});

  @override
  State<TaskItemView> createState() => _TaskItemViewState();
}

class _TaskItemViewState extends State<TaskItemView> {
  SessionManager sessionManager = SessionManager();

  @override
  Widget build(BuildContext context) {
    return Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(0),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Checkbox(
                value: widget.taskModel.completed,
                onChanged: (value) {
                  var taskModel = TaskModel(
                    id: widget.taskModel.id, // key
                    title: widget.taskModel.title,
                    description: widget.taskModel.description,
                    completed: !widget.taskModel.completed,
                    startDateTime: widget.taskModel.startDateTime,
                    stopDateTime: widget.taskModel.stopDateTime,
                    selectDateTime: widget.taskModel.selectDateTime,
                    startTime: widget.taskModel.startTime,
                    stopTime: widget.taskModel.stopTime,
                    priority: widget.taskModel.priority,
                    reminder: widget.taskModel.reminder,
                    lastEdiedDateTime: widget.taskModel.lastEdiedDateTime,
                  );
                  context
                      .read<TasksBloc>()
                      .add(UpdateTaskEvent(taskModel: taskModel));
                }),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: buildText(
                          '${widget.index + 1}. ${widget.taskModel.title}',
                          widget.taskModel.completed ? kGrey1 : kBlackColor,
                          textMedium,
                          FontWeight.w500,
                          TextAlign.start,
                          TextOverflow.clip,
                        ),
                      ),
                      if (widget.taskModel.reminder != 'None') ...[
                        Icon(
                          Icons.alarm,
                          size: 16,
                          color: kBlackColor,
                        )
                      ],
                      if (widget.taskModel.completed) ...[
                        const SizedBox(width: 1),
                        buildText(
                          '(Completed)',
                          kGrey1,
                          textSmall,
                          FontWeight.w500,
                          TextAlign.center,
                          TextOverflow.clip,
                        ),
                      ],
                      PopupMenuButton<int>(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10.0),
                        ),
                        color: kWhiteColor,
                        elevation: 1,
                        onSelected: (value) {
                          switch (value) {
                            case 0:
                              {
                                Navigator.pushNamed(context, Pages.updateTask,
                                    arguments: widget.taskModel);
                                break;
                              }
                            case 1:
                              {
                                context.read<TasksBloc>().add(DeleteTaskEvent(
                                    taskModel: widget.taskModel));
                                // delete task from db
                                sessionManager.deleteTask(widget.taskModel.id);
                                break;
                              }
                          }
                        },
                        itemBuilder: (BuildContext context) {
                          return [
                            PopupMenuItem<int>(
                              value: 0,
                              child: Row(
                                children: [
                                  SvgPicture.asset(
                                    'assets/svgs/edit.svg',
                                    width: 20,
                                  ),
                                  const SizedBox(
                                    width: 10,
                                  ),
                                  buildText(
                                      'Edit task',
                                      kBlackColor,
                                      textMedium,
                                      FontWeight.normal,
                                      TextAlign.start,
                                      TextOverflow.clip)
                                ],
                              ),
                            ),
                            PopupMenuItem<int>(
                              value: 1,
                              child: Row(
                                children: [
                                  SvgPicture.asset(
                                    'assets/svgs/delete.svg',
                                    width: 20,
                                  ),
                                  const SizedBox(
                                    width: 10,
                                  ),
                                  buildText(
                                      'Delete task',
                                      kRed,
                                      textMedium,
                                      FontWeight.normal,
                                      TextAlign.start,
                                      TextOverflow.clip)
                                ],
                              ),
                            ),
                          ];
                        },
                        child:
                            SvgPicture.asset('assets/svgs/vertical_menu.svg'),
                      ),
                    ],
                  ),
                  const SizedBox(
                    height: 5,
                  ),
                  buildText(
                    widget.taskModel.description,
                    widget.taskModel.completed ? kGrey2 : kGrey1,
                    textSmall,
                    FontWeight.normal,
                    TextAlign.start,
                    TextOverflow.clip,
                  ),
                  const SizedBox(
                    height: 15,
                  ),
                  Container(
                      padding: const EdgeInsets.symmetric(
                          vertical: 10, horizontal: 20),
                      decoration: BoxDecoration(
                          color: kPrimaryColor.withOpacity(.1),
                          borderRadius:
                              const BorderRadius.all(Radius.circular(5))),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              if ((widget.taskModel.selectDateTime != null &&
                                      widget.taskModel.selectDateTime!
                                          .isBefore(DateTime.now())) ||
                                  (widget.taskModel.stopDateTime != null &&
                                      widget.taskModel.stopDateTime!
                                          .isBefore(DateTime.now())))
                                ...[
                                  SvgPicture.asset(
                                  'assets/svgs/calender.svg',
                                  width: 12,
                                ),
                                const SizedBox(
                                  width: 10,
                                ),
                                Expanded(
                                    child: (widget.taskModel.startDateTime !=
                                                null &&
                                            widget.taskModel.stopDateTime !=
                                                null)
                                        ? buildText(
                                            '${formatDate(dateTime: widget.taskModel.startDateTime.toString())} - ${formatDate(dateTime: widget.taskModel.stopDateTime.toString())}',
                                            kRed,
                                            textTiny,
                                            FontWeight.w400,
                                            TextAlign.start,
                                            TextOverflow.clip)
                                        : buildText(
                                            formatDate(
                                                dateTime: widget
                                                    .taskModel.selectDateTime
                                                    .toString()),
                                            kRed,
                                            textTiny,
                                            FontWeight.w400,
                                            TextAlign.start,
                                            TextOverflow.clip,
                                          ))
                                ]
                              else ...[
                                SvgPicture.asset(
                                  'assets/svgs/calender.svg',
                                  width: 12,
                                ),
                                const SizedBox(
                                  width: 10,
                                ),
                                Expanded(
                                    child: (widget.taskModel.startDateTime !=
                                                null &&
                                            widget.taskModel.stopDateTime !=
                                                null)
                                        ? buildText(
                                            '${formatDate(dateTime: widget.taskModel.startDateTime.toString())} - ${formatDate(dateTime: widget.taskModel.stopDateTime.toString())}',
                                            kBlackColor,
                                            textTiny,
                                            FontWeight.w400,
                                            TextAlign.start,
                                            TextOverflow.clip)
                                        : buildText(
                                            formatDate(
                                                dateTime: widget
                                                    .taskModel.selectDateTime
                                                    .toString()),
                                            kBlackColor,
                                            textTiny,
                                            FontWeight.w400,
                                            TextAlign.start,
                                            TextOverflow.clip,
                                          ))
                              ]
                            ],
                          ),
                          const SizedBox(
                            height: 5,
                          ),
                          Row(
                            children: [
                              Icon(
                                Icons.access_time,
                                size: 14,
                                color: kGrey1,
                              ),
                              const SizedBox(
                                width: 6,
                              ),
                              buildText(
                                  (widget.taskModel.startTime != null &&
                                          widget.taskModel.stopTime != null)
                                      ? '${widget.taskModel.startTime?.format(context)} - ${widget.taskModel.stopTime?.format(context)}'
                                      : (widget.taskModel.startTime != null)
                                          ? '${widget.taskModel.startTime?.format(context)}'
                                          : (widget.taskModel.stopTime != null)
                                              ? '${widget.taskModel.stopTime?.format(context)}'
                                              : 'No time set',
                                  kBlackColor,
                                  textTiny,
                                  FontWeight.w400,
                                  TextAlign.start,
                                  TextOverflow.clip),
                            ],
                          )
                        ],
                      )),
                ],
              ),
            ),
            const SizedBox(
              width: 10,
            ),
          ],
        ));
  }
}
