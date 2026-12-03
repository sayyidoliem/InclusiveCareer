import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/accessibility_feedback.dart';

/// Percakapan AI lokal untuk prototipe. API key disimpan hanya di perangkat.
/// Integrasi provider AI dapat ditambahkan kemudian tanpa mengubah layar ini.
class AiChatPage extends StatefulWidget {
  const AiChatPage({super.key, this.jobContext});
  final String? jobContext;

  static Route<void> route({String? jobContext}) =>
      MaterialPageRoute(builder: (_) => AiChatPage(jobContext: jobContext));

  @override
  State<AiChatPage> createState() => _AiChatPageState();
}

class _ChatMessage {
  const _ChatMessage(this.text, {required this.fromUser});
  final String text;
  final bool fromUser;
}

class _AiChatPageState extends State<AiChatPage> {
  static const _apiKeyStorageKey = 'ai.apiKey';
  final _inputController = TextEditingController();
  final _apiKeyController = TextEditingController();
  final _scrollController = ScrollController();
  final _messages = <_ChatMessage>[];
  bool _isSending = false;
  bool _apiKeyVisible = false;

  @override
  void initState() {
    super.initState();
    _messages.add(
      _ChatMessage(
        widget.jobContext == null
            ? 'Halo! Saya bisa membantu membandingkan lowongan, menyiapkan pertanyaan, atau menjelaskan proses lamaran.'
            : 'Saya siap mendiskusikan lowongan ${widget.jobContext}. Anda bisa bertanya tentang tugas, aksesibilitas, gaji, atau proses rekrutmennya.',
        fromUser: false,
      ),
    );
    _loadApiKey();
  }

  Future<void> _loadApiKey() async {
    final prefs = await SharedPreferences.getInstance();
    if (mounted) {
      _apiKeyController.text = prefs.getString(_apiKeyStorageKey) ?? '';
    }
  }

  @override
  void dispose() {
    _inputController.dispose();
    _apiKeyController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _saveApiKey() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_apiKeyStorageKey, _apiKeyController.text.trim());
    if (!mounted) return;
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('API key disimpan di perangkat ini.')),
    );
  }

  Future<void> _sendMessage() async {
    final text = _inputController.text.trim();
    if (text.isEmpty || _isSending) return;
    AccessibilityFeedbackService.instance.triggerHaptic(context);
    setState(() {
      _messages.add(_ChatMessage(text, fromUser: true));
      _inputController.clear();
      _isSending = true;
    });

    final apiKey = _apiKeyController.text.trim();
    String response;
    try {
      response = apiKey.isEmpty
          ? _makeDemoResponse(text)
          : await _callGemini(apiKey);
    } catch (error) {
      response =
          'AI tidak dapat menjawab saat ini. Periksa API key dan koneksi internet, lalu coba lagi.';
    }
    if (!mounted) return;
    setState(() {
      _messages.add(_ChatMessage(response, fromUser: false));
      _isSending = false;
    });
    AccessibilityFeedbackService.instance.speak(context, response);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<String> _callGemini(String apiKey) async {
    final contents = <Map<String, dynamic>>[
      for (final message in _messages)
        {
          'role': message.fromUser ? 'user' : 'model',
          'parts': [
            {'text': message.text},
          ],
        },
    ];
    final contextText = widget.jobContext == null
        ? ''
        : '\nKonteks lowongan: ${widget.jobContext}';
    final response = await http
        .post(
          Uri.parse(
            'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent?key=${Uri.encodeQueryComponent(apiKey)}',
          ),
          headers: const {'Content-Type': 'application/json'},
          body: jsonEncode({
            'systemInstruction': {
              'parts': [
                {
                  'text':
                      'Anda adalah asisten karier InclusiveCareer. Jawab dalam Bahasa Indonesia, jelas, singkat, inklusif, dan jangan mengarang informasi lowongan. Ingatkan pengguna untuk mengonfirmasi informasi aksesibilitas kepada perusahaan.$contextText',
                },
              ],
            },
            'contents': contents,
            'generationConfig': {'maxOutputTokens': 700},
          }),
        )
        .timeout(const Duration(seconds: 30));
    final body = jsonDecode(response.body);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw StateError('Gemini request failed: ${response.statusCode}');
    }
    final candidates = body['candidates'];
    if (candidates is! List || candidates.isEmpty) {
      throw const FormatException('AI returned no candidates');
    }
    final parts = candidates.first['content']?['parts'];
    if (parts is! List) {
      throw const FormatException('AI returned no text');
    }
    final text = parts
        .whereType<Map>()
        .map((part) => part['text'])
        .whereType<String>()
        .join();
    if (text.trim().isEmpty) {
      throw const FormatException('AI returned empty text');
    }
    return text.trim();
  }

  String _makeDemoResponse(String question) {
    final lower = question.toLowerCase();
    if (lower.contains('akses') || lower.contains('akomodasi')) {
      return 'Untuk membahas aksesibilitas, tanyakan apakah fasilitas yang Anda perlukan tersedia, bagaimana proses meminta akomodasi, dan siapa kontak rekrutmennya. Informasi ini tetap perlu dikonfirmasi langsung kepada perusahaan.';
    }
    if (lower.contains('gaji') || lower.contains('salary')) {
      return 'Periksa rentang gaji, komponen tunjangan, dan apakah angka tersebut untuk bruto atau neto. Saya dapat membantu membuat daftar pertanyaan untuk rekruter.';
    }
    if (lower.contains('lamar') || lower.contains('cv')) {
      return 'Siapkan CV yang relevan, ringkasan pengalaman, dan kebutuhan akomodasi jika ingin menyampaikannya. Anda dapat menyimpan draf lamaran dari halaman detail lowongan.';
    }
    return 'Saya memahami pertanyaan Anda. Untuk jawaban yang akurat, bandingkan informasi di detail lowongan dengan kebutuhan Anda, lalu konfirmasi hal yang belum jelas kepada kontak rekrutmen.';
  }

  void _openApiKeyDialog() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Pengaturan AI'),
        content: TextField(
          controller: _apiKeyController,
          obscureText: !_apiKeyVisible,
          decoration: InputDecoration(
            labelText: 'API key (opsional)',
            hintText: 'Masukkan API key Anda sendiri',
            helperText:
                'Disimpan lokal. Jangan gunakan API key produksi pada aplikasi publik.',
            suffixIcon: IconButton(
              tooltip: _apiKeyVisible ? 'Sembunyikan' : 'Tampilkan',
              onPressed: () => setState(() => _apiKeyVisible = !_apiKeyVisible),
              icon: Icon(
                _apiKeyVisible ? Icons.visibility_off : Icons.visibility,
              ),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Batal'),
          ),
          FilledButton(onPressed: _saveApiKey, child: const Text('Simpan')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tanya AI'),
        actions: [
          IconButton(
            tooltip: 'Pengaturan API key',
            onPressed: _openApiKeyDialog,
            icon: const Icon(Icons.key_outlined),
          ),
          IconButton(
            tooltip: 'Bacakan percakapan',
            onPressed: () => AccessibilityFeedbackService.instance.speak(
              context,
              _messages.map((m) => m.text).join('. '),
              force: true,
            ),
            icon: const Icon(Icons.volume_up_outlined),
          ),
        ],
      ),
      body: Column(
        children: [
          if (widget.jobContext != null)
            Container(
              width: double.infinity,
              color: colors.primaryContainer,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Text(
                'Konteks: ${widget.jobContext}',
                style: TextStyle(color: colors.onPrimaryContainer),
              ),
            ),
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final message = _messages[index];
                return Align(
                  alignment: message.fromUser
                      ? Alignment.centerRight
                      : Alignment.centerLeft,
                  child: Container(
                    constraints: const BoxConstraints(maxWidth: 680),
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: message.fromUser
                          ? colors.primaryContainer
                          : colors.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(message.text),
                  ),
                );
              },
            ),
          ),
          if (_isSending) const LinearProgressIndicator(minHeight: 2),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: TextField(
                      controller: _inputController,
                      minLines: 1,
                      maxLines: 4,
                      textInputAction: TextInputAction.newline,
                      decoration: const InputDecoration(
                        hintText: 'Tulis pertanyaan Anda...',
                        prefixIcon: Icon(Icons.chat_bubble_outline),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    tooltip: 'Kirim pertanyaan',
                    onPressed: _isSending ? null : _sendMessage,
                    icon: const Icon(Icons.send),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
