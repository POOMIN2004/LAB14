import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class WelcomeScreen extends StatefulWidget {
  String data;

  WelcomeScreen({super.key, required this.data});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  String token = '';

  // 🔥 เรียก Home API (ใช้ auth-token header)
  Future<http.Response> homeAPI(String token) async {
    var url = "http://10.0.2.2:3000/api/home";
    // ถ้าใช้มือถือจริง → เปลี่ยนเป็น IP เครื่องคอม

    var response = await http.get(
      Uri.parse(url),
      headers: {"auth-token": token},
    );

    print("Home status: ${response.statusCode}");
    print("Home body: ${response.body}");
    return response;
  }

  // 🔥 เรียก Special API (ใช้ Authorization: Bearer)
  Future<http.Response> specialAPI(String token) async {
    var url = "http://10.0.2.2:3000/api/user/special";

    var response = await http.get(
      Uri.parse(url),
      headers: {"Authorization": "Bearer $token"},
    );

    print("Special status: ${response.statusCode}");
    print("Special body: ${response.body}");
    return response;
  }

  void _showDialog(BuildContext context, String msg) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text("ผลลัพธ์"),
          content: Text(msg),
          actions: <Widget>[
            TextButton(
              child: const Text("OK"),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    print(widget.data);
    print(token);

    if (widget.data != '') {
      Map<String, dynamic> map = jsonDecode(widget.data);
      token = map['token'];
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Welcome')),
      body: Padding(
        padding: const EdgeInsets.all(10.0),
        child: Center(
          child: Column(
            children: [
              Text('Your token : $token', style: const TextStyle(fontSize: 16)),
              const SizedBox(height: 10),

              // 🔹 Connect Home
              ElevatedButton(
                onPressed: () async {
                  await homeAPI(token).then((res) {
                    _showDialog(context, res.body);
                  });
                },
                child: const Text('Connect Home with token'),
              ),

              const SizedBox(height: 10),

              // 🔹 Connect Special
              ElevatedButton(
                onPressed: () async {
                  await specialAPI(token).then((res) {
                    _showDialog(context, res.body);
                  });
                },
                style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                child: const Text('Connect Special with token'),
              ),

              const SizedBox(height: 10),

              // 🔹 Clear Token
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    widget.data = '';
                    token = '';
                  });
                },
                style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                child: const Text('Clear token'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
