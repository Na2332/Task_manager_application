import 'dart:convert';
import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:task_manager_app/components/bottom_nav_bar.dart';
import 'package:task_manager_app/components/custom_app_bar.dart';
import 'package:task_manager_app/components/widgets.dart';
import 'package:task_manager_app/tasks/presentation/pages/login_screen.dart';
import 'package:task_manager_app/utils/color_palette.dart';
import 'package:task_manager_app/utils/font_sizes.dart';
import 'package:task_manager_app/utils/session_manager.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({Key? key}) : super(key: key);

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  TextEditingController uNameController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  TextEditingController confirmPasswordController = TextEditingController();
  var sessionManager = SessionManager();

  void handleSignUp(BuildContext context) async {
    late String baseURL;

    if (!kIsWeb && Platform.isAndroid) {
      baseURL = 'http://192.168.1.107:3000';
    } else {
      baseURL = 'http://localhost:3000';
    }

    final url = Uri.parse('$baseURL/register');
    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'username': uNameController.text,
          'password': passwordController.text
        }),
      );

      debugPrint('SIgn up data is fire at ${DateTime.now()}');
      debugPrint('Respond body: ${response.body}');

      if (response.statusCode == 201) {
        // Sign-up successful, auto log in
        await sessionManager.setLoginStatus(true);
        await sessionManager.saveUsername(uNameController.text);
        // Navigate to the main app screen
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (_) => CustomBottomNavBar(),
          ),
        );
      } else {
        // Sign-up failed, show error message
        //final errorMessage = result['error'] ?? 'Unknown error occurred';
        final errorMessage =
            'Failed to sign up: ${response.statusCode} ${response.reasonPhrase}';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMessage),
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to sign up: $e'),
        ),
      );
    }
  }

  bool checkPasswordLength(BuildContext context) {
    if (passwordController.text.length < 6) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ScaffoldMessenger.maybeOf(context)?.showSnackBar(
            SnackBar(content: Text('Password must be more than 6 characters')));
      });
      return false;
    }

    return true;
  }

  bool checkConfirmPassword(BuildContext context) {
    if (passwordController.text != confirmPasswordController.text) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Passwords do not match. Please try again.',
            ),
          ),
        );
      });

      return false;
    } else {
      return true;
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
                            Icons.assignment_ind,
                            size: 80,
                            color: kBlackColor,
                          ),
                        ),
                        const SizedBox(height: 10),
                        buildText(
                          'Create new account',
                          kBlackColor,
                          textBold,
                          FontWeight.w600,
                          TextAlign.center,
                          TextOverflow.clip,
                        ),
                        const SizedBox(height: 10),
                        buildText(
                          'Welcome to Noties! Please enter your details.',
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
                        hintText: 'Enter your password (Min. 6 characters)',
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
                      '  Confirm Password',
                      kBlackColor,
                      textExtraLarge,
                      FontWeight.w600,
                      TextAlign.left,
                      TextOverflow.clip,
                    ),
                    const SizedBox(height: 5),
                    TextField(
                      controller: confirmPasswordController,
                      obscureText: true,
                      keyboardType: TextInputType.visiblePassword,
                      textInputAction: TextInputAction.done,
                      decoration: InputDecoration(
                        hintText: 'Confirm your password',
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
                        if (checkConfirmPassword(context) &&
                            checkPasswordLength(context)) {
                          handleSignUp(context);
                        }
                      },
                      child: buildText(
                        'Sign up',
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
                      'Already have an account?',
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
                          MaterialPageRoute(builder: (_) => LoginScreen()),
                        );
                      },
                      child: buildText(
                        'Sign In',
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
