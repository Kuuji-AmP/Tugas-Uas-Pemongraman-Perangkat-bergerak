import 'package:google_generative_ai/google_generative_ai.dart';

class ChatbotService {
  // Gunakan API Key BARU yang tadi sudah kamu tes berhasil
  static const String _apiKey = 'AIzaSyCQsOhKRO9STDTsUVb6UUCzk4_oLaahCTI'; 
  
  late final GenerativeModel _model;
  late final ChatSession _chatSession;

  ChatbotService() {
    // KITA GANTI DI SINI: Gunakan 'gemini-2.5-flash' sesuai daftar yang muncul
    _model = GenerativeModel(
      model: 'gemini-2.5-flash', 
      apiKey: _apiKey,
    );

    _chatSession = _model.startChat();
  }

  Future<String?> sendMessage(String message) async {
    try {
      final response = await _chatSession.sendMessage(Content.text(message));
      return response.text;
    } catch (e) {
      print('Error sending message to Gemini: $e');
      return "Maaf, ada gangguan teknis. Coba lagi sebentar lagi ya.";
    }
  }
}