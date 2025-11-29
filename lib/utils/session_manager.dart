import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:task_manager_app/tasks/data/local/data_sources/tasks_data_provider.dart';
import 'package:task_manager_app/tasks/data/local/model/task_model.dart';
import 'package:task_manager_app/tasks/data/repository/task_repository.dart';
import 'package:task_manager_app/tasks/presentation/bloc/tasks_bloc.dart';

const String _isLoggedInKey = 'isLoggedIn';
const String _usernameKey = 'username';
const String _passwordKey = 'password';

class SessionManager {
  TasksStore tasksStore = TasksStore();

  Future<bool> signUpUser(String username, String password) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();

    if (prefs.containsKey(_usernameKey)) {
      // User already exists
      return false;
    }

    await prefs.setString(_usernameKey, username);
    await prefs.setString(_passwordKey, password);
    // Log in after sign up
    await prefs.setBool(_isLoggedInKey, true);
    return true;
  }

  Future<bool> loginUser(String username, String password) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final storedUsername = prefs.getString(_usernameKey);
    final storedPassword = prefs.getString(_passwordKey);

    if (storedUsername == username && storedPassword == password) {
      await prefs.setBool(_isLoggedInKey, true);
      return true;
    }
    return false;
  }

  Future<void> saveUsername(String username) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString('loggedInUsername', username);
  }

  Future<String?> getUsername() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString('loggedInUsername');
  }

  Future<String?> fetchUId(String? username) async {
    final String baseURL = (!kIsWeb && Platform.isAndroid)
        ? 'http://192.168.1.107:3000'
        : 'http://localhost:3000';

    final url = Uri.parse('$baseURL/getUId');

    if (!await getLoginStatus()) {
      debugPrint('User didn\'t log in yet.');
      return null;
    }

    debugPrint('User name to find ID: $username');

    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'username': username}),
      );

      if (response.statusCode == 200) {
        final returnData = jsonDecode(response.body);
        return returnData['uId'].toString();
      } else {
        debugPrint('Failed to fetch user ID: ${response.statusCode}');
        return null;
      }
    } catch (e) {
      debugPrint('{ error: $e }');
      return null;
    }
  }

  Future<void> setLoginStatus(bool isLoggedIn) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_isLoggedInKey, isLoggedIn);
  }

  Future<bool> getLoginStatus() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_isLoggedInKey) ?? false;
  }

  Future<void> logOut() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.remove(_isLoggedInKey);
    await prefs.remove('loggedInUsername');
    var name = await getUsername();
    debugPrint(name);
  }

  String? formatDateForMySQL(DateTime? dateTime) {
    if (dateTime == null) return null;
    // For DATE column, use:
    return '${dateTime.year.toString().padLeft(4, '0')}-'
        '${dateTime.month.toString().padLeft(2, '0')}-'
        '${dateTime.day.toString().padLeft(2, '0')}';
  }

  String? formatDateTimeForMySQL(DateTime? dateTime) {
    if (dateTime == null) {
      return null;
    }

    return '${dateTime.year.toString().padLeft(4, '0')}-'
        '${dateTime.month.toString().padLeft(2, '0')}-'
        '${dateTime.day.toString().padLeft(2, '0')} '
        '${dateTime.hour.toString().padLeft(2, '0')}:'
        '${dateTime.minute.toString().padLeft(2, '0')}:'
        '${dateTime.second.toString().padLeft(2, '0')}';
  }

  Future<void> addItem(TaskModel taskModel, String? userId) async {
    final String baseURL = (!kIsWeb && Platform.isAndroid)
        ? 'http://192.168.1.107:3000'
        : 'http://localhost:3000';

    final url = Uri.parse('$baseURL/addTask');

    try {
      final respond = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'tId': taskModel.id,
          'tTitle': taskModel.title,
          'tDes': taskModel.description,
          'tStartDate': formatDateForMySQL(taskModel.startDateTime),
          'tStopDate': formatDateForMySQL(taskModel.stopDateTime),
          'tSelectDate': formatDateForMySQL(taskModel.selectDateTime),
          'tStartTime': taskModel.startTime != null
              ? '${taskModel.startTime!.hour}:${taskModel.startTime!.minute}'
              : null,
          'tStopTime': taskModel.stopTime != null
              ? '${taskModel.stopTime!.hour}:${taskModel.stopTime!.minute}'
              : null,
          'tPriority': taskModel.priority,
          'tReminder': taskModel.reminder,
          'tStatus': taskModel.completed ? 1 : 0,
          'tUId': userId,
          'tLastEdited': formatDateTimeForMySQL(taskModel.lastEdiedDateTime),
        }),
      );

      if (respond.statusCode == 201) {
        debugPrint('{ Task add to db successfully }');
        debugPrint(respond.body);
      } else {
        debugPrint('{ Fail to add task to db: ${respond.statusCode} }');
      }
    } catch (e) {
      debugPrint('{ error: $e }');
    }
  }

  Future<void> updateTaskToDB(TaskModel taskModel) async {
    if (!await getLoginStatus()) {
      debugPrint('User didn\'t log in yet.');
      return;
    }

    final String baseURL = (!kIsWeb && Platform.isAndroid)
        ? 'http://192.168.1.107:3000'
        : 'http://localhost:3000';

    final url = Uri.parse('$baseURL/updateTask/${taskModel.id}');

    try {
      final response = await http.put(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'tTitle': taskModel.title,
          'tDes': taskModel.description,
          'tStartDate': formatDateForMySQL(taskModel.startDateTime),
          'tStopDate': formatDateForMySQL(taskModel.stopDateTime),
          'tSelectDate': formatDateForMySQL(taskModel.selectDateTime),
          'tStartTime': taskModel.startTime != null
              ? '${taskModel.startTime!.hour}:${taskModel.startTime!.minute}'
              : null,
          'tStopTime': taskModel.stopTime != null
              ? '${taskModel.stopTime!.hour}:${taskModel.stopTime!.minute}'
              : null,
          'tPriority': taskModel.priority,
          'tReminder': taskModel.reminder,
          'tStatus': taskModel.completed ? 1 : 0,
          'tLastEdited': formatDateTimeForMySQL(taskModel.lastEdiedDateTime),
        }),
      );

      if (response.statusCode == 200) {
        debugPrint('Task updated successfully.');
      } else {
        debugPrint('Failed to update item: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('{ error: $e }');
    }
  }

  Future<void> deleteTask(String taskId) async {
    final String baseURL = (!kIsWeb && Platform.isAndroid)
        ? 'http://192.168.1.107:3000'
        : 'http://localhost:3000';

    final url = Uri.parse('$baseURL/deleteTask/$taskId');

    if (!await getLoginStatus()) {
      debugPrint('User didn\'t log in yet.');
      return;
    }

    try {
      final response = await http.delete(url);

      if (response.statusCode == 200) {
        debugPrint('Task deleted successfully.');
      } else {
        debugPrint('Failed to delete item: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('{ error: $e }');
    }
  }

  Future<void> fetchTasksFromDB(String? userId) async {
    if (!await getLoginStatus()) {
      debugPrint('User didn\'t log in yet.');
      return;
    }

    final String baseURL = (!kIsWeb && Platform.isAndroid)
        ? 'http://192.168.1.107:3000'
        : 'http://localhost:3000';

    final url = Uri.parse('$baseURL/fetchTasks/$userId');

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        List<dynamic> data = jsonDecode(response.body);
        Map<int, dynamic> dataMapped = {
          for (int i = 0; i < data.length; i++) i: data[i],
        };
        //debugPrint('{ Reuturn Data: $dataMapped }');
        tasksStore.setTasks(dataMapped);
      } else {
        debugPrint('Failed to fetch Task: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('{ error: $e }');
    }
  }
}

// Class for login db
class LoginAuth {
  Future<Map<String, dynamic>> login(String username, String password) async {
    late String baseURL;

    if (!kIsWeb && Platform.isAndroid) {
      baseURL = 'http://192.168.1.107:3000';
    } else {
      baseURL = 'http://localhost:3000';
    }

    final url = Uri.parse('$baseURL/login');
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final SessionManager sessionManager = SessionManager();

    try {
      debugPrint('Sending data');
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'username': username, 'password': password}),
      );

      // Log in success.
      if (response.statusCode == 200) {
        final logInData = jsonDecode(response.body);
        await prefs.setBool(_isLoggedInKey, true);
        await sessionManager.saveUsername(username);
        return {'success': true, 'data': logInData};
      } else {
        return {
          'error':
              'Fail to log in: ${response.statusCode} ${response.reasonPhrase}'
        };
      }
    } catch (e) {
      return {'err': 'Failed to Log in: $e'};
    }
  }
}

class TasksStore {
  static Map<int, dynamic> tasksDataDB = {};
  late TaskRepository taskRepository;
  late TasksBloc tasksBloc;
  late dynamic state;

  Future<void> setUp() async {
    SharedPreferences preferences = await SharedPreferences.getInstance();
    taskRepository =
        TaskRepository(taskDataProvider: TaskDataProvider(preferences));
    tasksBloc = TasksBloc(taskRepository);
    state = tasksBloc.state;
  }

  void setTasks(Map<int, dynamic> fetchDatas) {
    tasksDataDB = fetchDatas;
  }

  Map<int, dynamic> getTasks() {
    //debugPrint('Current data in tasksDataDB: $tasksDataDB');
    return tasksDataDB;
  }
}
