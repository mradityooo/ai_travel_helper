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
      debugShowCheckedModeBanner: false,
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

  String _selectedLanguage = "Indonesia";

  final List<String> _languages = [
    "Indonesia",
    "English",
  ];

  Future<void> _getRecommendation() async {
    if (_controller.text.isEmpty) return;
    setState(() => _loading = true);

    final url = Uri.parse(
      "https://generativelanguage.googleapis.com/v1/models/gemini-2.5-flash:generateContent",
    );

    final prompt =
        "Jawab dalam bahasa $_selectedLanguage. "
        "Beri 3 rekomendasi tempat wisata di Indonesia sesuai minat berikut, "
        "tampilkan dengan format poin + deskripsi singkat yang mudah dibaca: "
        "${_controller.text}";

    final body = {
      "contents": [
        {
          "parts": [
            {"text": prompt}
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
      backgroundColor: const Color(0xffF3F7F6),
      appBar: AppBar(
        title: const Text("AI Travel Helper"),
        centerTitle: true,
      ),

      body: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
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

            Row(
              children: [
                const Text("Bahasa Output: ",
                    style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(width: 12),

                DropdownButton<String>(
                  value: _selectedLanguage,
                  items: _languages
                      .map((lang) => DropdownMenuItem(
                            value: lang,
                            child: Text(lang),
                          ))
                      .toList(),
                  onChanged: (value) {
                    setState(() => _selectedLanguage = value!);
                  },
                ),
              ],
            ),

            const SizedBox(height: 10),

            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _loading ? null : _getRecommendation,
                icon: const Icon(Icons.travel_explore),
                label: _loading
                    ? const Padding(
                        padding: EdgeInsets.all(6),
                        child: CircularProgressIndicator(),
                      )
                    : const Text("Dapatkan Rekomendasi"),
              ),
            ),

            const SizedBox(height: 14),

            Expanded(
              child: _response == null
                  ? const Center(
                      child: Text(
                        "Belum ada hasil.\nMasukkan minat wisata lalu tekan tombol.",
                        textAlign: TextAlign.center,
                      ),
                    )
                  : Card(
                      elevation: 3,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: SingleChildScrollView(
                          child: Text(
                            _response!,
                            style: const TextStyle(height: 1.4),
                          ),
                        ),
                      ),
                    ),
            )
          ],
        ),
      ),
    );
  }
}
