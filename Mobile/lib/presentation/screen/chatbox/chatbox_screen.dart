import 'package:flutter/material.dart';
import 'package:trove/core/services/service_provider.dart';

class ChatboxScreen extends StatefulWidget {
  const ChatboxScreen({super.key});
  @override
  State<ChatboxScreen> createState() => _ChatboxScreenState();
}
class _ChatboxScreenState extends State<ChatboxScreen> {
  final input = TextEditingController();
  final List<Map<String, dynamic>> messages = [];
  bool busy = false;
  @override
  void dispose() { input.dispose(); super.dispose(); }
  Future<void> send() async {
    final text = input.text.trim();
    if (busy || text.isEmpty) return;
    setState(() { busy = true; messages.add({'role': 'user', 'parts': [{'text': text}]}); input.clear(); });
    try {
      final response = await serviceProvider.apiClient.dio.post('/api/v1/ai/generate', data: {
        'contents': messages.toList(),
        'systemInstruction': {'parts': [{'text': 'Bạn là trợ lý Trove, giúp khám phá địa điểm và lập kế hoạch. Trả lời bằng tiếng Việt.'}]},
      });
      final answer = response.data['data']?['candidates']?[0]?['content']?['parts']?[0]?['text'];
      if (answer == null) throw Exception('Không có phản hồi');
      if (mounted) setState(() => messages.add({'role': 'model', 'parts': [{'text': answer}]}));
    } catch (_) {
      if (mounted) {
        setState(() { messages.removeLast(); input.text = text; });
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Không thể gửi. Vui lòng đăng nhập hoặc thử lại sau.')));
      }
    } finally { if (mounted) setState(() => busy = false); }
  }
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Trợ lý Trove AI')),
    body: SafeArea(child: Column(children: [
      Expanded(child: messages.isEmpty ? const Center(child: Text('Bạn muốn đi đâu hôm nay?')) : ListView.builder(
        padding: const EdgeInsets.all(16), itemCount: messages.length,
        itemBuilder: (context, i) => ListTile(
          leading: Icon(messages[i]['role'] == 'user' ? Icons.person : Icons.auto_awesome),
          title: Text(messages[i]['parts'][0]['text']),
        ),
      )),
      if (busy) const LinearProgressIndicator(),
      Padding(padding: const EdgeInsets.all(12), child: Row(children: [
        Expanded(child: TextField(controller: input, enabled: !busy, onSubmitted: (_) => send(), decoration: const InputDecoration(hintText: 'Hỏi Trove AI...'))),
        IconButton(onPressed: busy ? null : send, icon: const Icon(Icons.send)),
      ])),
    ])),
  );
}

