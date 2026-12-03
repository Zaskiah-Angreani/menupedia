import 'package:flutter/material.dart';
import '../models/restaurant_store.dart';
import '../services/groq_chat_service.dart';
import '../widgets/app_text_styles.dart';

class AgentNyamnyamScreen extends StatefulWidget {
  final List<RestaurantMap> restaurants;
  final GroqChatService? chatService;

  const AgentNyamnyamScreen({
    super.key,
    this.restaurants = const [],
    this.chatService,
  });

  @override
  State<AgentNyamnyamScreen> createState() => _AgentNyamnyamScreenState();
}

class _AgentNyamnyamScreenState extends State<AgentNyamnyamScreen> {
  static const Color _brandOrange = Color(0xFFFF6B00);

  late final GroqChatService _chatService =
      widget.chatService ?? GroqChatService();
  final TextEditingController _inputController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  final List<ChatMessage> _messages = [];
  bool _isLoading = false;

  static const List<String> _quickPrompts = [
    'Rekomendasi makanan Nusantara',
    'Restoran yang masih tersedia',
    'Menu hemat di bawah Rp40rb',
    'Rekomendasi tempat makan Western',
  ];

  @override
  void initState() {
    super.initState();
    _addWelcomeMessage();
  }

  @override
  void dispose() {
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _addWelcomeMessage() {
    _messages
      ..clear()
      ..add(
        ChatMessage(
          role: 'assistant',
          content:
              'Halo! Saya Agent Nyamnyam, asisten kuliner AI di MenuPedia. '
              'Mau cari restoran apa hari ini di Medan? Saya bisa bantu rekomendasikan menu, kisaran harga, atau restoran yang masih tersedia untuk reservasi!',
        ),
      );
  }

  void _resetChat() {
    if (_isLoading) return;
    setState(_addWelcomeMessage);
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    });
  }

  Future<void> _sendMessage([String? presetText]) async {
    final text = (presetText ?? _inputController.text).trim();
    if (text.isEmpty || _isLoading) return;

    if (presetText == null) {
      _inputController.clear();
    }

    setState(() {
      _messages.add(ChatMessage(role: 'user', content: text));
      _isLoading = true;
    });
    _scrollToBottom();

    try {
      // Kirim percakapan tanpa pesan sambutan awal agar prompt tetap ringkas.
      final historyToSend =
          _messages.length > 1 ? _messages.sublist(1) : _messages;

      final reply = await _chatService.sendMessage(
        history: historyToSend,
        restaurants: widget.restaurants,
      );

      if (!mounted) return;
      setState(() {
        _messages.add(ChatMessage(role: 'assistant', content: reply));
      });
    } catch (e) {
      if (!mounted) return;
      final cleanError = e.toString().replaceFirst('Exception: ', '');
      setState(() {
        _messages.add(
          ChatMessage(
            role: 'assistant',
            content: cleanError,
            isError: true,
          ),
        );
      });
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
        _scrollToBottom();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final showQuickPrompts = _messages.length == 1 && !_isLoading;

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        titleSpacing: 0,
        title: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: _brandOrange.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.smart_toy_rounded,
                color: _brandOrange,
                size: 20,
              ),
            ),
            const SizedBox(width: 10),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Agent Nyamnyam', style: AppTextStyles.cardTitle),
                Text(
                  'Asisten Kuliner AI',
                  style: TextStyle(
                    fontFamily: AppTextStyles.fontFamily,
                    fontSize: 11,
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded, color: Colors.black87),
            tooltip: 'Mulai Ulang Chat',
            onPressed: _resetChat,
          ),
        ],
      ),
      body: Column(
        children: [
          if (!_chatService.isConfigured)
            Container(
              width: double.infinity,
              color: const Color(0xFFFFF3E0),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                children: [
                  const Icon(Icons.info_outline, color: _brandOrange, size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      !_chatService.isEnvLoaded
                          ? 'File .env belum terbaca di build ini. Silakan Stop lalu jalankan ulang aplikasi (flutter run).'
                          : 'GROQ_API_KEY di .env belum terbaca/diisi. Jika baru mengedit .env, silakan Stop lalu jalankan ulang aplikasi.',
                      style: AppTextStyles.caption.copyWith(
                        color: Colors.brown[800],
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length + (_isLoading ? 1 : 0),
              itemBuilder: (context, index) {
                if (_isLoading && index == _messages.length) {
                  return _buildTypingBubble();
                }
                return _buildMessageBubble(_messages[index]);
              },
            ),
          ),
          if (showQuickPrompts)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _quickPrompts.map((prompt) {
                    return ActionChip(
                      label: Text(
                        prompt,
                        style: AppTextStyles.caption.copyWith(
                          color: _brandOrange,
                          fontWeight: FontWeight.w500,
                          fontSize: 12,
                        ),
                      ),
                      backgroundColor: Colors.white,
                      side: BorderSide(
                        color: _brandOrange.withValues(alpha: 0.35),
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      onPressed: () => _sendMessage(prompt),
                    );
                  }).toList(),
                ),
              ),
            ),
          _buildInputBar(),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(ChatMessage message) {
    final isUser = message.role == 'user';
    final bubbleColor = isUser
        ? _brandOrange
        : message.isError
            ? const Color(0xFFFFEBEE)
            : Colors.white;
    final textColor = isUser
        ? Colors.white
        : message.isError
            ? Colors.red[800]!
            : Colors.black87;

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.78,
        ),
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: bubbleColor,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft: Radius.circular(isUser ? 16 : 4),
            bottomRight: Radius.circular(isUser ? 4 : 16),
          ),
          border: isUser
              ? null
              : Border.all(
                  color: message.isError
                      ? Colors.red.withValues(alpha: 0.25)
                      : Colors.grey.withValues(alpha: 0.18),
                ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!isUser) ...[
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    message.isError
                        ? Icons.error_outline
                        : Icons.smart_toy_rounded,
                    size: 14,
                    color: message.isError ? Colors.red[700] : _brandOrange,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'Agent Nyamnyam',
                    style: TextStyle(
                      fontFamily: AppTextStyles.fontFamily,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: message.isError ? Colors.red[700] : _brandOrange,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
            ],
            SelectableText(
              message.content,
              style: AppTextStyles.body.copyWith(
                color: textColor,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTypingBubble() {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(16),
            topRight: Radius.circular(16),
            bottomLeft: Radius.circular(4),
            bottomRight: Radius.circular(16),
          ),
          border: Border.all(color: Colors.grey.withValues(alpha: 0.18)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(
              width: 14,
              height: 14,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: _brandOrange,
              ),
            ),
            const SizedBox(width: 10),
            Text(
              'Agent Nyamnyam sedang mengetik...',
              style: AppTextStyles.caption.copyWith(fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInputBar() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _inputController,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => _sendMessage(),
                minLines: 1,
                maxLines: 4,
                style: AppTextStyles.body,
                decoration: InputDecoration(
                  hintText: 'Tanya Agent Nyamnyam...',
                  hintStyle: AppTextStyles.caption,
                  filled: true,
                  fillColor: Colors.grey[100],
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Material(
              color: _isLoading ? Colors.grey[400] : _brandOrange,
              shape: const CircleBorder(),
              child: IconButton(
                icon: const Icon(Icons.send_rounded, color: Colors.white),
                tooltip: 'Kirim Pesan',
                onPressed: _isLoading ? null : () => _sendMessage(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
