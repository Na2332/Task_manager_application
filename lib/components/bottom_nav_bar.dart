import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:task_manager_app/tasks/presentation/pages/account_screen.dart';
import 'package:task_manager_app/tasks/presentation/pages/tasks_screen.dart';
import 'package:task_manager_app/tasks/presentation/pages/activity_screen.dart';
import 'package:task_manager_app/tasks/presentation/pages/calendar_screen.dart';
import 'package:task_manager_app/utils/color_palette.dart';
import '../page_not_found.dart';

class CustomBottomNavBar extends StatefulWidget {
    const CustomBottomNavBar({Key? key}) : super(key: key);

    @override
    State<CustomBottomNavBar> createState() => _CustomBottomNavBarState();
}

class _CustomBottomNavBarState extends State<CustomBottomNavBar> {
    int _selectedIndex = 0;

    final List<Widget> _pages = [
        const TasksScreen(),
        const CalendarScreen(),
        const ActivityScreen(),
        const AccountScreen(),
        const PageNotFound(), // Placeholder for 404
    ];

    void onTappedItem (int index) {
        setState(() {
            _selectedIndex = index;
        });
    }

    @override
    Widget build(BuildContext context) {
        return AnnotatedRegion<SystemUiOverlayStyle>(
            value: const SystemUiOverlayStyle(
                statusBarColor: Colors.transparent,
            ),
            child: Scaffold(
                body: _pages[_selectedIndex],
                bottomNavigationBar: BottomNavigationBar(
                    backgroundColor: kPrimaryColor,
                    currentIndex: _selectedIndex,
                    onTap: onTappedItem,
                    items: const [
                        // Home
                        BottomNavigationBarItem(
                            icon: Icon(Icons.home),
                            label: 'Home',
                        ),
                        // Calendar
                        BottomNavigationBarItem(
                            icon: Icon(Icons.calendar_today),
                            label: 'Calendar',
                        ),
                        // Activity
                        BottomNavigationBarItem(
                            icon: Icon(Icons.addchart),
                            label: 'Activity',
                        ),
                        // Account
                        BottomNavigationBarItem(
                            icon: Icon(Icons.account_box),
                            label: 'Account',
                        ),                        
                    ],
                ), 
            ),
        );
    }
}
