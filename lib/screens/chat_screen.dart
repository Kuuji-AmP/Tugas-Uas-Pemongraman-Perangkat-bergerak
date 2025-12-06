import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/chatbot_service.dart';

// --- MODEL PESAN ---
class Message {
  final int id;
  final String text;
  final bool isUser;
  final DateTime time;

  Message({
    required this.id,
    required this.text,
    required this.isUser,
    required this.time,
  });
}

// --- SCREEN UTAMA ---
class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _inputController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  
  // Service untuk menghubungi AI (pastikan file chatbot_service.dart sudah ada)
  final ChatbotService _chatbotService = ChatbotService();
  
  // Status loading saat bot berpikir
  bool _isTyping = false;

  // Data pesan awal (History Chat)
  final List<Message> _messages = [
    Message(
      id: 1,
      text: "Halo! Selamat datang di Chatwell. Saya di sini untuk mendengarkan Anda. Bagaimana perasaan Anda hari ini?",
      isUser: false,
      time: DateTime.now(),
    ),
  ];

  // Fungsi untuk mengirim pesan
  void _sendMessage() async {
    if (_inputController.text.trim().isEmpty) return;

    final String textToSend = _inputController.text;

    // 1. Tampilkan pesan user ke layar
    setState(() {
      _messages.add(Message(
        id: _messages.length + 1,
        text: textToSend,
        isUser: true,
        time: DateTime.now(),
      ));
      _isTyping = true; // Nyalakan indikator loading "Sedang mengetik..."
    });

    _inputController.clear();
    _scrollToBottom();

    // 2. Minta jawaban dari Chatbot Service (AI)
    final String botResponse = await _chatbotService.sendMessage(textToSend) ?? "Maaf, saya tidak mengerti.";

    // 3. Tampilkan jawaban bot ke layar
    if (mounted) {
      setState(() {
        _isTyping = false; // Matikan indikator loading
        _messages.add(Message(
          id: _messages.length + 1,
          text: botResponse,
          isUser: false,
          time: DateTime.now(),
        ));
      });
      _scrollToBottom();
    }
  }

  // Fungsi scroll otomatis ke bawah saat ada pesan baru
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

  // Fungsi menampilkan modal pencarian
  void _showSearchModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const SearchModal(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF6240ED), Color(0xFF8065F2)],
            ),
          ),
        ),
        title: const Text(
          "Chatwell",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        leading: Builder(
          builder: (context) => IconButton(
            icon: const Icon(Icons.menu, color: Colors.white),
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search, color: Colors.white),
            onPressed: _showSearchModal,
          ),
        ],
        elevation: 4,
      ),
      drawer: const ChatSidebar(), // Memanggil widget Sidebar di bawah
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              // Jumlah item = pesan + 1 (jika sedang mengetik)
              itemCount: _messages.length + (_isTyping ? 1 : 0),
              itemBuilder: (context, index) {
                // Jika index melebihi pesan yang ada, tampilkan indikator mengetik
                if (index == _messages.length) {
                  return const Padding(
                    padding: EdgeInsets.only(bottom: 16),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Chip(
                        label: Text(
                          "Sedang mengetik...",
                          style: TextStyle(fontSize: 10, color: Colors.grey),
                        ),
                        backgroundColor: Colors.transparent,
                        shape: StadiumBorder(side: BorderSide(color: Colors.transparent)),
                      ),
                    ),
                  );
                }
                
                final message = _messages[index];
                return _buildMessageBubble(message);
              },
            ),
          ),
          _buildInputArea(),
        ],
      ),
    );
  }

  // Widget untuk Gelembung Pesan (Chat Bubble)
  Widget _buildMessageBubble(Message message) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        mainAxisAlignment: message.isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Avatar Bot (Kiri)
          if (!message.isUser) ...[
            const CircleAvatar(
              backgroundColor: Color(0xFF8065F2),
              child: Icon(Icons.smart_toy, color: Colors.white, size: 20),
            ),
            const SizedBox(width: 8),
          ],
          
          // Bubble Teks
          Flexible(
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: message.isUser ? const Color(0xFF8065F2) : Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(20),
                  topRight: const Radius.circular(20),
                  bottomLeft: Radius.circular(message.isUser ? 20 : 0),
                  bottomRight: Radius.circular(message.isUser ? 0 : 20),
                ),
                boxShadow: [
                  BoxShadow(
                    // Menggunakan withValues agar support Flutter terbaru
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 5,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    message.text,
                    style: TextStyle(
                      color: message.isUser ? Colors.white : Colors.black87,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    DateFormat('HH:mm').format(message.time),
                    style: TextStyle(
                      color: message.isUser ? Colors.white70 : Colors.grey,
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Avatar User (Kanan)
          if (message.isUser) ...[
            const SizedBox(width: 8),
            const CircleAvatar(
              backgroundColor: Colors.grey,
              child: Icon(Icons.person, color: Colors.white, size: 20),
            ),
          ],
        ],
      ),
    );
  }

  // Widget untuk Area Input Teks
  Widget _buildInputArea() {
    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.white,
      child: Row(
        children: [
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(25),
              ),
              child: TextField(
                controller: _inputController,
                decoration: const InputDecoration(
                  hintText: "Ceritakan keluh kesah Anda...",
                  border: InputBorder.none,
                ),
                // Kirim pesan saat tombol Enter ditekan
                onSubmitted: (_) => _sendMessage(),
              ),
            ),
          ),
          const SizedBox(width: 8),
          CircleAvatar(
            backgroundColor: const Color(0xFF8065F2),
            child: IconButton(
              icon: const Icon(Icons.send, color: Colors.white, size: 20),
              onPressed: _sendMessage,
            ),
          ),
        ],
      ),
    );
  }
}

// ------------------------------------------------------------------
// WIDGET TAMBAHAN (SIDEBAR & SEARCH MODAL)
// ------------------------------------------------------------------

class ChatSidebar extends StatelessWidget {
  const ChatSidebar({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Column(
        children: [
          UserAccountsDrawerHeader(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF6240ED), Color(0xFF8065F2)],
              ),
            ),
            accountName: const Text("John Doe"),
            accountEmail: const Text("john.doe@email.com"),
            currentAccountPicture: const CircleAvatar(
              backgroundColor: Colors.white,
              child: Icon(Icons.person, color: Color(0xFF8065F2)),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.add_comment_outlined, color: Color(0xFF8065F2)),
            title: const Text("New Chat"),
            onTap: () => Navigator.pop(context),
          ),
          ListTile(
            leading: const Icon(Icons.search, color: Color(0xFF8065F2)),
            title: const Text("Search Chat"),
            onTap: () => Navigator.pop(context),
          ),
          ListTile(
            leading: const Icon(Icons.medical_services_outlined, color: Color(0xFF8065F2)),
            title: const Text("Professional Support"),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/professional');
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text("Logout", style: TextStyle(color: Colors.red)),
            onTap: () {
              Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
            },
          ),
        ],
      ),
    );
  }
}

class SearchModal extends StatelessWidget {
  const SearchModal({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.9,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: const BoxDecoration(
              gradient: LinearGradient(colors: [Color(0xFF6240ED), Color(0xFF8065F2)]),
              borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.close, color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const Expanded(
                      child: Text("Search", style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
                    ),
                    const SizedBox(width: 48), // Spacer penyeimbang
                  ],
                ),
                const SizedBox(height: 16),
                TextField(
                  decoration: InputDecoration(
                    hintText: "Cari percakapan...",
                    fillColor: Colors.white,
                    filled: true,
                    prefixIcon: const Icon(Icons.search, color: Colors.grey),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(30),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                const Text("Suggested Topics", style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: ["Stress", "Anxiety", "Motivation", "Sleep", "Self-Care"]
                      .map((topic) => Chip(
                            label: Text(topic, style: const TextStyle(color: Color(0xFF8065F2))),
                            backgroundColor: const Color(0xFF8065F2).withValues(alpha: 0.1),
                            shape: const StadiumBorder(side: BorderSide(color: Colors.transparent)),
                          ))
                      .toList(),
                ),
                const SizedBox(height: 32),
                const Text("Recent Searches", style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                ListTile(
                  leading: const Icon(Icons.history, color: Colors.grey),
                  title: const Text("Managing work stress"),
                  onTap: () {},
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}