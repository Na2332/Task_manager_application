import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:task_manager_app/components/bottom_nav_bar.dart';
import 'package:task_manager_app/components/custom_app_bar.dart';
import 'package:task_manager_app/components/widgets.dart';
import 'package:task_manager_app/utils/color_palette.dart';
import 'package:task_manager_app/utils/font_sizes.dart';
import 'package:task_manager_app/utils/session_manager.dart';
import 'package:task_manager_app/tasks/presentation/pages/login_screen.dart';

class AccountScreen extends StatefulWidget {
  const AccountScreen({Key? key}) : super(key: key);

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  TextEditingController uNameController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  bool? isLoggedIn;
  String? logInUser;
  SessionManager sessionManager = SessionManager();
  String? userId;

  @override
  void initState() {
    super.initState();
    _loadLoginStatus();
    _loadLogInUsername();
  }

  Future<void> _loadLoginStatus() async {
    final status = await SessionManager().getLoginStatus();

    if (status == false) {
      // Navigate to login screen if not logged in
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const LoginScreen()),
        );
      }
    } else {
      setState(() {
        isLoggedIn = status;
      });
    }
  }

  Future<void> _loadLogInUsername() async {
    final username = await SessionManager().getUsername();
    setState(() {
      logInUser = username;
    });
  }

  @override
  Widget build(BuildContext context) {
    var size = MediaQuery.of(context).size;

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
            body: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => FocusScope.of(context).unfocus(),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(20),
                        child: buildText(
                          'User Account',
                          kBlackColor,
                          textXExtraLarge,
                          FontWeight.w800,
                          TextAlign.center,
                          TextOverflow.clip,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(10),
                        child: buildText(
                          '$logInUser',
                          kBlackColor,
                          textExtraLarge,
                          FontWeight.w600,
                          TextAlign.center,
                          TextOverflow.clip,
                        ),
                      ),
                      Icon(Icons.account_circle,
                          size: size.width * 0.3, color: kGrey2),
                      SizedBox(height: 5),
                      buildText(
                        'You are logged in.',
                        kGrey1,
                        textSmall,
                        FontWeight.w400,
                        TextAlign.center,
                        TextOverflow.clip,
                      ),
                      SizedBox(height: 20),
                      Center(
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: kPrimaryColor,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 40, vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          onPressed: () async {
                            await SessionManager().logOut();

                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    const CustomBottomNavBar(),
                              ),
                            );
                          },
                          child: buildText(
                            'Log Out',
                            kWhiteColor,
                            textExtraLarge,
                            FontWeight.w600,
                            TextAlign.center,
                            TextOverflow.clip,
                          ),
                        ),
                      ),
                      const SizedBox(height: 30),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ));
  }
}
