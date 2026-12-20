import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

/// Pratinjau pesan WhatsApp yang sudah disiapkan. Penjual bisa mengedit
/// teks, menyalin, atau langsung membuka WhatsApp dengan pesan terisi.
/// Widget ini hanya menampilkan UI; pengiriman dilakukan lewat [onSend].
class WhatsAppSheet extends StatefulWidget {
  final String recipientName;
  final String recipientPhone;
  final String initialMessage;
  final Future<bool> Function(String message) onSend;

  const WhatsAppSheet({
    super.key,
    required this.recipientName,
    required this.recipientPhone,
    required this.initialMessage,
    required this.onSend,
  });

  @override
  State<WhatsAppSheet> createState() => _WhatsAppSheetState();
}

class _WhatsAppSheetState extends State<WhatsAppSheet> {
  late final TextEditingController _text =
      TextEditingController(text: widget.initialMessage);
  bool _sending = false;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final message = _text.text.trim();
    if (message.isEmpty || _sending) return;
    setState(() => _sending = true);
    final opened = await widget.onSend(message);
    if (!mounted) return;
    setState(() => _sending = false);
    if (opened) Get.back<void>();
  }

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: _text.text));
    Get.snackbar('Tersalin', 'Pesan disalin ke clipboard');
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + bottomInset),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Kirim kabar ke ${widget.recipientName}',
                  style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 2),
              Text('WhatsApp ${widget.recipientPhone}',
                  style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: 12),
              TextField(
                controller: _text,
                minLines: 6,
                maxLines: 12,
                decoration: const InputDecoration(
                  labelText: 'Pesan (boleh diedit)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              Row(children: [
                OutlinedButton.icon(
                  onPressed: _copy,
                  icon: const Icon(Icons.copy),
                  label: const Text('Salin'),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: _sending ? null : _send,
                    icon: _sending
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.chat),
                    label: const Text('Kirim via WhatsApp'),
                  ),
                ),
              ]),
              Align(
                alignment: Alignment.center,
                child: TextButton(
                  onPressed: () => Get.back<void>(),
                  child: const Text('Nanti saja'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
