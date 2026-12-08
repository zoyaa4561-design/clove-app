import 'package:flutter/material.dart';
import '../state/clove_store.dart';
import '../theme/clove_theme.dart';

class ChatScreen extends StatefulWidget {
  final String? initialProductName;
  const ChatScreen({super.key, this.initialProductName});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _msgCtrl = TextEditingController();
  String? _productContext;

  @override
  void initState() {
    super.initState();
    _productContext = widget.initialProductName;
  }

  @override
  Widget build(BuildContext context) {
    final store = CloveStoreScope.of(context);
    final user = store.currentUser;
    final customerId = user?.id ?? '1';
    final thread = store.chatMessages.where((m) => m.customerId == customerId).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Chat Admin CLOVE')),
      body: Column(
        children: [
          if (_productContext != null)
            Container(
              color: CloveColors.softBeige,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text('Menanyakan: $_productContext',
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, size: 18),
                    onPressed: () => setState(() => _productContext = null),
                  ),
                ],
              ),
            ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: thread.length,
              itemBuilder: (ctx, idx) {
                final m = thread[idx];
                final isMe = m.senderRole == 'customer';
                return Align(
                  alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(12),
                    constraints: const BoxConstraints(maxWidth: 280),
                    decoration: BoxDecoration(
                      color: isMe ? CloveColors.forestGreen : CloveColors.cardCream,
                      borderRadius: BorderRadius.circular(16),
                      border: isMe ? null : Border.all(color: CloveColors.borderCream),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (m.productName != null)
                          Text('Produk: ${m.productName}',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: isMe ? CloveColors.champagneGold : CloveColors.forestGreen,
                              )),
                        Text(m.message,
                            style: TextStyle(color: isMe ? const Color(0xFFFAF9F6) : CloveColors.charcoal)),
                        const SizedBox(height: 4),
                        Text(m.createdAtLabel,
                            style: TextStyle(fontSize: 10, color: isMe ? Colors.white70 : Colors.black45)),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _msgCtrl,
                      decoration: const InputDecoration(hintText: 'Tulis pesan ke Admin...'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    style: IconButton.styleFrom(backgroundColor: CloveColors.forestGreen),
                    icon: const Icon(Icons.send, color: Color(0xFFFAF9F6)),
                    onPressed: () {
                      if (_msgCtrl.text.trim().isEmpty) return;
                      store.sendChatMessage(
                        customerId: customerId,
                        customerName: user?.name ?? 'Pelanggan',
                        senderRole: 'customer',
                        senderName: user?.name ?? 'Pelanggan',
                        message: _msgCtrl.text.trim(),
                        productName: _productContext,
                      );
                      _msgCtrl.clear();
                      setState(() => _productContext = null);
                    },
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
