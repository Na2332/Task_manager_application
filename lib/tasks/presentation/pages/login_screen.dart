import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:task_manager_app/components/bottom_nav_bar.dart';
import 'package:task_manager_app/components/custom_app_bar.dart';
import 'package:task_manager_app/components/widgets.dart';
import 'package:task_manager_app/tasks/presentation/pages/signUp_screen.dart';
import 'package:task_manager_app/utils/color_palette.dart';
import 'package:task_manager_app/utils/font_sizes.dart';
import 'package:task_manager_app/utils/session_manager.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({Key? key}) : super(key: key);

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  TextEditingController uNameController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  bool? isLoggedIn;
  SessionManager sessionManager = SessionManager();

  void handleLogIn(BuildContext context) async {
    LoginAuth logInAuth = LoginAuth();
    final result =
        await logInAuth.login(uNameController.text, passwordController.text);

    if (result['success'] == true) {
      // Log-in successful, navigate to the main app screen
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => CustomBottomNavBar(),
        ),
      );
    } else {
      // Sign-up failed, show error message
      final errorMessage = result['error'] ?? 'Unknown error occurred';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(errorMessage),
        ),
      );
    }
  }

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
      ),
      child: Scaffold(
        appBar: CustomAppBar(
          title: 'Noties',
          titleColor: kWhiteColor,
          backgroundColor: kPrimaryColor,
          showBackArrow: false,
        ),
        body: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => FocusScope.of(context).unfocus(),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: ListView(
              children: [
                // User is not logged in, show login form
                Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const SizedBox(height: 10),
                    Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: kGrey3,
                            borderRadius: BorderRadius.circular(100),
                            border: Border.all(color: kPrimaryColor, width: 8),
                          ),
                          child: Icon(
                            Icons.lock,
                            size: 80,
                            color: kBlackColor,
                          ),
                        ),
                        const SizedBox(height: 10),
                        buildText(
                          'Sign In your account',
                          kBlackColor,
                          textBold,
                          FontWeight.w600,
                          TextAlign.center,
                          TextOverflow.clip,
                        ),
                        const SizedBox(height: 10),
                        buildText(
                          'Welcome back! Please enter your details.',
                          kBlackColor,
                          textSmall,
                          FontWeight.w400,
                          TextAlign.center,
                          TextOverflow.clip,
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Divider(color: kGrey2),
                    const SizedBox(height: 20),
                  ],
                ),
                Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    buildText(
                      '  Username',
                      kBlackColor,
                      textExtraLarge,
                      FontWeight.w600,
                      TextAlign.left,
                      TextOverflow.clip,
                    ),
                    const SizedBox(height: 5),
                    TextField(
                      controller: uNameController,
                      keyboardType: TextInputType.text,
                      textInputAction: TextInputAction.next,
                      decoration: InputDecoration(
                        hintText: 'Enter your username',
                        hintStyle: TextStyle(
                          color: kGrey1,
                          fontSize: 16,
                          fontWeight: FontWeight.w400,
                        ),
                        filled: true,
                        fillColor: kWhiteColor,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide(
                            color: kPrimaryColor,
                            width: 1,
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide(
                            color: kGrey2,
                            width: 1,
                          ),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                            vertical: 15, horizontal: 20),
                      ),
                      style: TextStyle(
                        color: kBlackColor,
                        fontSize: 16,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    const SizedBox(height: 20),
                    buildText(
                      '  Password',
                      kBlackColor,
                      textExtraLarge,
                      FontWeight.w600,
                      TextAlign.left,
                      TextOverflow.clip,
                    ),
                    const SizedBox(height: 5),
                    TextField(
                      controller: passwordController,
                      obscureText: true,
                      keyboardType: TextInputType.visiblePassword,
                      textInputAction: TextInputAction.done,
                      decoration: InputDecoration(
                        hintText: 'Enter your password',
                        hintStyle: TextStyle(
                          color: kGrey1,
                          fontSize: 16,
                          fontWeight: FontWeight.w400,
                        ),
                        filled: true,
                        fillColor: kWhiteColor,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide(
                            color: kPrimaryColor,
                            width: 1,
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide(
                            color: kGrey2,
                            width: 1,
                          ),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                            vertical: 15, horizontal: 20),
                      ),
                      style: TextStyle(
                        color: kBlackColor,
                        fontSize: 16,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    const SizedBox(height: 25),
                  ],
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    ElevatedButton(
                      style: ButtonStyle(
                        foregroundColor: MaterialStateProperty.all(kBlackColor),
                        backgroundColor: MaterialStateProperty.all(kWhiteColor),
                        padding: MaterialStateProperty.all(
                          const EdgeInsets.symmetric(
                              vertical: 15, horizontal: 55),
                        ),
                        shape: MaterialStateProperty.all(
                          RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                      onPressed: () {
                        Navigator.of(context).pushReplacement(
                          MaterialPageRoute(
                              builder: (_) => CustomBottomNavBar()),
                        );
                      },
                      child: buildText(
                        'Cancel',
                        kBlackColor,
                        textExtraLarge,
                        FontWeight.w600,
                        TextAlign.center,
                        TextOverflow.clip,
                      ),
                    ),
                    ElevatedButton(
                      style: ButtonStyle(
                        foregroundColor: MaterialStateProperty.all(kWhiteColor),
                        backgroundColor:
                            MaterialStateProperty.all(kPrimaryColor),
                        padding: MaterialStateProperty.all(
                          const EdgeInsets.symmetric(
                              vertical: 15, horizontal: 55),
                        ),
                        shape: MaterialStateProperty.all(
                          RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                      onPressed: () {
                        handleLogIn(context);
                      },
                      child: buildText(
                        'Login',
                        kWhiteColor,
                        textExtraLarge,
                        FontWeight.w600,
                        TextAlign.center,
                        TextOverflow.clip,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 30),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    buildText(
                      'Don\'t have an account?',
                      kBlackColor,
                      textMedium,
                      FontWeight.w400,
                      TextAlign.center,
                      TextOverflow.clip,
                    ),
                    const SizedBox(width: 5),
                    TextButton(
                      onPressed: () {
                        Navigator.of(context).pushReplacement(
                          MaterialPageRoute(builder: (_) => SignUpScreen()),
                        );
                      },
                      child: buildText(
                        'Sign Up',
                        kPrimaryColor,
                        textMedium,
                        FontWeight.w600,
                        TextAlign.center,
                        TextOverflow.clip,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
