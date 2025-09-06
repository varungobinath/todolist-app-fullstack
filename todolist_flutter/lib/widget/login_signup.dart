import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'main_page.dart';

class LoginSignupPage extends StatefulWidget {
  const LoginSignupPage({super.key});

  @override
  State<LoginSignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends State<LoginSignupPage> {
  final TextEditingController usernameController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  bool isLogin = true;
  var userId = -1;

  @override
  void dispose() {
    usernameController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> signup() async {
    FocusScope.of(context).unfocus(); // unfocus before doing anything
    final String username = usernameController.text.trim();
    final String password = passwordController.text.trim();

    if (username.isEmpty || password.isEmpty) {
      showDialog(
        context: context,
        builder: (_) {
          return AlertDialog(
            title: Text('Error'),
            content: Text('Please enter a username and password.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text('OK'),
              ),
            ],
          );
        },
      );
      return;
    }

    try {
      final uri = Uri.parse(
          "http://10.0.2.2:8080/auth/signup?username=$username&password=$password");
      final response = await http.post(uri);
      if (response.statusCode == 200) {
        userId = int.parse(response.body);
        await showDialog(
          context: context,
          builder: (_) {
            return AlertDialog(
              title: Text('Registration Successful'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text('OK'),
                ),
              ],
            );
          },
        );
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => MainPage(userId: userId)),
        );
        print(userId);
      } else if (response.statusCode == 409) {
        showDialog(
          context: context,
          builder: (_) {
            return AlertDialog(
              title: Text('Username Already Exists'),
              content: Text('Please choose a different username.'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text('OK'),
                ),
              ],
            );
          },
        );
      } else if (response.statusCode == 500) {
        showDialog(
          context: context,
          builder: (_) {
            return AlertDialog(
              title: Text('Internal Server Error'),
              content: Text('Please try again later.'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text('OK'),
                ),
              ],
            );
          },
        );
      }
    } catch (e) {
      showDialog(
        context: context,
        builder: (_) {
          return AlertDialog(
            title: Text('Error'),
            content: Text('Please try again later.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text('OK'),
              ),
            ],
          );
        },
      );
    }
  }

  Future<void> login() async {
    FocusScope.of(context).unfocus();
    final String username = usernameController.text.trim();
    final String password = passwordController.text.trim();

    if (username.isEmpty || password.isEmpty) {
      showDialog(
        context: context,
        builder: (_) {
          return AlertDialog(
            title: Text('Error'),
            content: Text('Please enter a username and password.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text('OK'),
              ),
            ],
          );
        },
      );
      return;
    }

    try {
      final uri = Uri.parse(
          "http://10.0.2.2:8080/auth/login?username=$username&password=$password");
      final response = await http.get(uri);
      if (response.statusCode == 200) {
        userId = int.parse(response.body);
        await showDialog(
          context: context,
          builder: (_) {
            return AlertDialog(
              title: Text('Login Successful'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text('OK'),
                ),
              ],
            );
          },
        );
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => MainPage(userId: userId)),
        );
        print(userId);
      } else if (response.statusCode == 404) {
        showDialog(
          context: context,
          builder: (_) {
            return AlertDialog(
              title: Text('Username Not Found'),
              content: Text('Please enter your correct username.'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text('OK'),
                ),
              ],
            );
          },
        );
      } else if (response.statusCode == 401) {
        showDialog(
          context: context,
          builder: (_) {
            return AlertDialog(
              title: Text('Wrong Password'),
              content: Text('Enter your correct password.'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text('OK'),
                ),
              ],
            );
          },
        );
      } else if (response.statusCode == 500) {
        showDialog(
          context: context,
          builder: (_) {
            return AlertDialog(
              title: Text('Internal Server Error'),
              content: Text('Please try again later.'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text('OK'),
                ),
              ],
            );
          },
        );
      }
    } catch (e) {
      showDialog(
        context: context,
        builder: (_) {
          return AlertDialog(
            title: Text('Error'),
            content: Text('Please try again later.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text('OK'),
              ),
            ],
          );
        },
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: FocusScope.of(context).unfocus,
      child: Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                padding: EdgeInsets.zero,
                margin: EdgeInsets.zero,
                child: Text(
                  (isLogin) ? 'LOGIN' : 'SIGN UP',
                  style: TextStyle(
                    fontSize: 40,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Roboto',
                  ),
                ),
              ),
              SizedBox(height: 25),
              Container(
                width: 350,
                child: TextField(
                  controller: usernameController,
                  decoration: InputDecoration(
                    hintText: "Enter your Username",
                    labelText: "Username",
                    prefixIcon: Icon(Icons.person),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(
                        width: 2,
                        style: BorderStyle.none,
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(height: 30),
              Container(
                width: 350,
                child: TextField(
                  obscureText: true,
                  controller: passwordController,
                  decoration: InputDecoration(
                    hintText: "Enter your Password",
                    labelText: "Password",
                    prefixIcon: Icon(Icons.password),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(
                        width: 2,
                        style: BorderStyle.none,
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(height: 30),
              SizedBox(
                width: 180,
                child: ElevatedButton(
                  onPressed: () {
                    if (isLogin) {
                      login();
                    } else {
                      signup();
                    }
                  },
                  child: Text(isLogin ? 'LOGIN' : 'SIGN UP'),
                  style: ElevatedButton.styleFrom(
                    foregroundColor: Colors.black,
                    side: BorderSide(
                      width: 2,
                      style: BorderStyle.none,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ).copyWith(
                    overlayColor: MaterialStateProperty.all(Colors.black),
                  ),
                ),
              ),
              SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(isLogin
                      ? 'Don\'t have an account?\t\t'
                      : 'Already have an account?\t\t'),
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        isLogin = !isLogin;
                      });
                    },
                    child: Text(
                      isLogin ? 'Sign Up' : 'Login',
                      style: TextStyle(
                        color: Colors.blue,
                        fontWeight: FontWeight.bold,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
