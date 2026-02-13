import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:cheque_trans/screens/home_screen.dart';

class LoginScreen extends StatelessWidget {
  LoginScreen({super.key});

  final TextEditingController usernameController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  bool isValidUsername(String username) {
    return RegExp(r'^[a-zA-Z0-9]+$').hasMatch(username);
  }

  Future<bool> loginUser(String username, String password) async {

    final response = await http.post(
      Uri.parse("http://192.168.18.7:8000/api/login/"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "username": username,
        "password": password
      }),
    );

    final data = jsonDecode(response.body);
    return data["success"];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("ChequeTrans")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [

            /// Username Field
            TextField(
              controller: usernameController,
              decoration: const InputDecoration(
                labelText: "Username",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 20),

            /// Password Field
            TextField(
              controller: passwordController,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: "Password",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 20),

            /// Login Button
            ElevatedButton(
              onPressed: () async {

                String username = usernameController.text.trim();
                String password = passwordController.text.trim();


                if (!isValidUsername(username) || username.isEmpty || password.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Please enter valid username and password.")),
                  );
                  return;
                }

                bool success = await loginUser(username, password);

                  if (success) {
                    // Only navigate if server says login is successful
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => HomeScreen(username: username)),
                    );
                  } else {
                    // Show error
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Invalid username or password")),
                    );
                  }
              },
              child: const Text("Login"),
            ),
          ],
        ),
      ),
    );
  }
}