import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'config.dart';

void main() {
  runApp(const TravelAIApp());
}

class TravelAIApp extends StatelessWidget {
  const TravelAIApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AI Travel Helper',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      home: const TravelPage(),
    );
  }
}

class TravelPage extends StatefulWidget {
  const TravelPage({super.key});

  @override
  State<TravelPage> createState() => _TravelPageState();
}

class _TravelPageState extends State<TravelPage> {
  final TextEditingController _controller = TextEditingController();
  String? _response;
  bool _loading = false;

 Future<void> _getRecommendation() async {
  if (_controller.text.isEmpty) return;

  setState(() => _loading = true);

  final url = Uri.parse(
    "https://generativelanguage.googleapis.com/v1/models/gemini-2.5-flash:generateContent",
  );

  final body = {
    "contents": [
      {
        "parts": [
          {
            "text":
                "Beri rekomendasi 3 tempat wisata di Indonesia sesuai minat berikut, dengan penjelasan singkat dan ramah pengguna: ${_controller.text}"
          }
        ]
      }
    ]
  };

  try {
    final res = await http.post(
      url,
      headers: {
        "Content-Type": "application/json",
        "x-goog-api-key": geminiApiKey,
      },
      body: jsonEncode(body),
    );

    print("STATUS: ${res.statusCode}");
    print("BODY: ${res.body}");

    if (res.statusCode == 200) {
      final data = jsonDecode(res.body);
      final text =
          data["candidates"]?[0]?["content"]?["parts"]?[0]?["text"];

      setState(() {
        _response = text ?? "AI tidak mengembalikan teks.";
        _loading = false;
      });
    } else {
      setState(() {
        _response = "Request gagal: ${res.statusCode}\n${res.body}";
        _loading = false;
      });
    }
  } catch (e) {
    setState(() {
      _response = "Terjadi error jaringan / parsing:\n$e";
      _loading = false;
    });
  }
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("AI Travel Helper"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Text(
              "Masukkan minat wisata Anda",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _controller,
              decoration: const InputDecoration(
                hintText: "Contoh: Pantai, Pegunungan, Kuliner",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _loading ? null : _getRecommendation,
              child: _loading
                  ? const CircularProgressIndicator()
                  : const Text("Dapatkan Rekomendasi"),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: SingleChildScrollView(
                child: _response == null
                    ? const Text("Belum ada hasil.")
                    : Card(
                        elevation: 2,
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Text(_response!),
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
