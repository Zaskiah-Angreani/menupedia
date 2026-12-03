import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:menupedia/screens/agent_nyamnyam_screen.dart';
import 'package:menupedia/services/groq_chat_service.dart';

void main() {
  testWidgets('Agent Nyamnyam menampilkan chat awal dan membalas pesan',
      (WidgetTester tester) async {
    dotenv.loadFromString(
      envString: '''
GROQ_API_KEY=gsk_test_dummy_key
GROQ_BASE_URL=https://api.groq.com/openai/v1
GROQ_MODEL=openai/gpt-oss-120b
''',
    );

    final mockClient = MockClient((request) async {
      expect(request.url.toString(),
          'https://api.groq.com/openai/v1/chat/completions');
      expect(request.headers['Authorization'], 'Bearer gsk_test_dummy_key');

      final body = jsonDecode(request.body) as Map<String, dynamic>;
      expect(body['temperature'], 0.2);
      final messages = body['messages'] as List;
      final systemPrompt = (messages.first as Map)['content'] as String;
      expect(systemPrompt, contains('ATURAN KETAT RUANG LINGKUP'));
      expect(systemPrompt, contains('Maaf, saya tidak tahu'));

      return http.Response(
        jsonEncode({
          'choices': [
            {
              'message': {
                'content':
                    '* ***Soto Medan Kesawan***, ratingnya **4.8**!\n## Menu Favorit',
              }
            }
          ]
        }),
        200,
      );
    });

    final service = GroqChatService(client: mockClient);

    await tester.pumpWidget(
      MaterialApp(
        home: AgentNyamnyamScreen(chatService: service),
      ),
    );

    expect(find.text('Agent Nyamnyam'), findsNWidgets(2));
    expect(find.text('Rekomendasi makanan Nusantara'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Rekomendasi soto enak');
    await tester.tap(find.byIcon(Icons.send_rounded));
    await tester.pump();
    await tester.pumpAndSettle();

    expect(find.text('Rekomendasi soto enak'), findsOneWidget);
    expect(
      find.text('- Soto Medan Kesawan, ratingnya 4.8!\nMenu Favorit'),
      findsOneWidget,
    );
  });
}
