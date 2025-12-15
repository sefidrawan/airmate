import 'package:flutter/material.dart';
import '../../data/services/ai_service.dart';
import '../../data/services/theme_service.dart';
import '../theme/app_palette.dart';
import '../widgets/airmate_mascot.dart';
import '../theme/app_dimens.dart';

// WICHTIG: Der Klassenname muss AiCoachScreen sein!
class AiCoachScreen extends StatefulWidget {
  const AiCoachScreen({super.key});

  @override
  State<AiCoachScreen> createState() => _AiCoachScreenState();
}

class _AiCoachScreenState extends State<AiCoachScreen> {
  final AiService _aiService = AiService();
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  final List<Map<String, String>> _messages = [
    {'role': 'ai', 'text': 'Hallo! Ich bin Airmate. Ich habe deine Werte analysiert. Wie kann ich dir heute helfen?'}
  ];

  bool _isLoading = false;

  void _sendMessage() async {
    if (_controller.text.trim().isEmpty) return;

    final userText = _controller.text;
    _controller.clear();

    setState(() {
      _messages.add({'role': 'user', 'text': userText});
      _isLoading = true;
    });

    _scrollToBottom();

    final aiResponse = await _aiService.sendMessage(userText);

    if (mounted) {
      setState(() {
        _messages.add({'role': 'ai', 'text': aiResponse});
        _isLoading = false;
      });
      _scrollToBottom();
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<AppPalette>(
        valueListenable: ThemeService().paletteNotifier,
        builder: (context, colors, child) {
          return Scaffold(
            backgroundColor: colors.background,
            appBar: AppBar(
              title: Text("Airmate Coach", style: TextStyle(color: colors.textPrimary, fontWeight: FontWeight.bold)),
              backgroundColor: colors.surface,
              elevation: 0,
              iconTheme: IconThemeData(color: colors.primary),
            ),
            body: Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.all(AppDimens.p16),
                    itemCount: _messages.length,
                    itemBuilder: (context, index) {
                      final msg = _messages[index];
                      final isUser = msg['role'] == 'user';

                      return Row(
                        mainAxisAlignment: isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (!isUser) const Padding(
                            padding: EdgeInsets.only(right: 8.0, top: 0),
                            child: AirmateMascot(size: 32),
                          ),
                          Flexible(
                            child: Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: isUser ? colors.primary : colors.surface,
                                borderRadius: BorderRadius.circular(16).copyWith(
                                  topLeft: isUser ? const Radius.circular(16) : Radius.zero,
                                  topRight: isUser ? Radius.zero : const Radius.circular(16),
                                ),
                                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 4, offset: const Offset(0, 2))],
                              ),
                              child: Text(
                                msg['text']!,
                                style: TextStyle(
                                    color: isUser ? colors.textInverse : colors.textPrimary,
                                    fontSize: AppDimens.fontBody,
                                    height: 1.4
                                ),
                              ),
                            ),
                          ),
                          if (isUser) const SizedBox(width: 40),
                          if (!isUser) const SizedBox(width: 40),
                        ],
                      );
                    },
                  ),
                ),

                if (_isLoading)
                  Padding(
                    padding: const EdgeInsets.only(left: 16, bottom: 8),
                    child: Row(
                      children: [
                        const AirmateMascot(size: 20),
                        const SizedBox(width: 8),
                        Text("schreibt...", style: TextStyle(fontSize: 12, color: colors.textSecondary, fontStyle: FontStyle.italic)),
                      ],
                    ),
                  ),

                Container(
                  padding: const EdgeInsets.all(AppDimens.p16),
                  decoration: BoxDecoration(
                      color: colors.surface,
                      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, -5))]
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _controller,
                          style: TextStyle(color: colors.textPrimary),
                          decoration: InputDecoration(
                            hintText: "Frag Airmate...",
                            hintStyle: TextStyle(color: colors.textSecondary),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(25), borderSide: BorderSide.none),
                            filled: true,
                            fillColor: colors.background,
                            contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                          ),
                          onSubmitted: (_) => _sendMessage(),
                        ),
                      ),
                      const SizedBox(width: 12),
                      FloatingActionButton(
                        mini: true,
                        backgroundColor: colors.primary,
                        elevation: 2,
                        onPressed: _sendMessage,
                        child: Icon(Icons.send_rounded, color: colors.textInverse, size: 20),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }
    );
  }
}