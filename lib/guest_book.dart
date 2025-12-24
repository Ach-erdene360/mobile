// Dart async library - Future, async/await
import 'dart:async';

// Flutter Material Design
import 'package:flutter/material.dart';

// GuestBookMessage model
import 'guest_book_message.dart';
// Widgets - StyledButton, Paragraph гэх мэт
import 'src/widgets.dart';

// GuestBook class - Зочдын дэвтэр widget
// StatefulWidget - State-тэй widget (form state, text controller)
class GuestBook extends StatefulWidget {
  // Constructor
  // [addMessage] - Мессеж нэмэх функц (required)
  // [messages] - Мессежүүдийн жагсаалт (required)
  const GuestBook({
    super.key,
    required this.addMessage,
    required this.messages,
  });

  // Мессеж нэмэх функц (FutureOr<void> = Future<void> эсвэл void)
  final FutureOr<void> Function(String message) addMessage;
  // Мессежүүдийн жагсаалт
  final List<GuestBookMessage> messages;

  // createState() - State үүсгэх
  @override
  State<GuestBook> createState() => _GuestBookState();
}

// _GuestBookState class - GuestBook-ийн state
// Underscore (_) prefix = private класс
class _GuestBookState extends State<GuestBook> {
  // Form key - Form validation-д ашиглах
  final _formKey = GlobalKey<FormState>(debugLabel: '_GuestBookState');
  // Text controller - Text field-ийн утга удирдах
  final _controller = TextEditingController();

  // build method - Widget tree бүтээх
  @override
  Widget build(BuildContext context) {
    // Column - Босоо чиглэлд widget-ууд байрлуулах
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start, // Зүүн талд зэрэгцүүлэх
      children: [
        // Padding - Бүх талд 8px padding
        Padding(
          padding: const EdgeInsets.all(8.0),
          // Form - Form validation-тэй form
          child: Form(
            key: _formKey, // Form key
            // Row - Хэвтээ чиглэлд байрлуулах
            child: Row(
              children: [
                // Expanded - Үлдсэн зайг эзлэх
                Expanded(
                  // TextFormField - Form validation-тэй text field
                  child: TextFormField(
                    controller: _controller, // Text controller
                    decoration: const InputDecoration(
                      hintText: 'Leave a message', // Placeholder текст
                    ),
                    // validator - Утга шалгах функц
                    validator: (value) {
                      // Null эсвэл хоосон бол алдааны мессеж
                      if (value == null || value.isEmpty) {
                        return 'Enter your message to continue';
                      }
                      return null; // Алдаа байхгүй
                    },
                  ),
                ),
                const SizedBox(width: 8), // 8px зай
                // StyledButton - Илгээх товч
                StyledButton(
                  onPressed: () async {
                    // Form validation шалгах
                    if (_formKey.currentState!.validate()) {
                      // Мессеж нэмэх
                      await widget.addMessage(_controller.text);
                      // Text field-г цэвэрлэх
                      _controller.clear();
                    }
                  },
                  // Row - Icon болон текст
                  child: Row(
                    children: const [
                      Icon(Icons.send), // Илгээх icon
                      SizedBox(width: 4), // 4px зай
                      Text('SEND'), // 'SEND' текст
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8), // 8px зай
        // for loop - Мессежүүдийг харуулах
        for (var message in widget.messages)
          Paragraph('${message.name}: ${message.message}'), // Мессеж Paragraph widget
        const SizedBox(height: 8), // 8px зай
      ],
    );
  }
}
