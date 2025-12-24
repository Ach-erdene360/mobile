// Copyright 2022 The Flutter Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

// Flutter Material Design
import 'package:flutter/material.dart';

// Header class - Гарчиг widget
// StatelessWidget - State байхгүй widget
class Header extends StatelessWidget {
  // Constructor
  // [heading] - Гарчиг текст (positional parameter)
  const Header(this.heading, {super.key});
  // Гарчиг текст (final = утга нэг л удаа өгөгдөнө)
  final String heading;

  // build method - Widget tree бүтээх
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(8.0), // Бүх талд 8px padding
    // Text - Гарчиг текст
    child: Text(heading, style: const TextStyle(fontSize: 24)), // 24px үсэг
  );
}

// Paragraph class - Догол мөр widget
class Paragraph extends StatelessWidget {
  // Constructor
  // [content] - Догол мөрийн текст
  const Paragraph(this.content, {super.key});
  // Догол мөрийн текст
  final String content;
  // build method
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4), // Хэвтээ 8px, босоо 4px
    // Text - Догол мөрийн текст
    child: Text(content, style: const TextStyle(fontSize: 18)), // 18px үсэг
  );
}

// IconAndDetail class - Icon болон мэдээлэл widget
class IconAndDetail extends StatelessWidget {
  // Constructor
  // [icon] - Icon data
  // [detail] - Мэдээлэл текст
  const IconAndDetail(this.icon, this.detail, {super.key});
  // Icon data (Material Icons гэх мэт)
  final IconData icon;
  // Мэдээлэл текст
  final String detail;

  // build method
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(8.0), // Бүх талд 8px padding
    // Row - Хэвтээ чиглэлд байрлуулах
    child: Row(
      children: [
        Icon(icon), // Icon widget
        const SizedBox(width: 8), // 8px зай
        Text(detail, style: const TextStyle(fontSize: 18)), // Мэдээлэл текст (18px)
      ],
    ),
  );
}

// StyledButton class - Загварлагдсан товч widget
class StyledButton extends StatelessWidget {
  // Constructor
  // [child] - Товч доторх widget (required)
  // [onPressed] - Дарахад дуудагдах функц (required)
  const StyledButton({required this.child, required this.onPressed, super.key});
  // Товч доторх widget
  final Widget child;
  // Дарахад дуудагдах функц (void Function() = параметргүй, утга буцаахгүй)
  final void Function() onPressed;

  // build method
  @override
  Widget build(BuildContext context) => OutlinedButton(
    // style - Товчны загвар
    style: OutlinedButton.styleFrom(
      side: const BorderSide(color: Colors.deepPurple), // Deep purple хүрээ
    ),
    onPressed: onPressed, // Дарахад дуудагдах функц
    child: child, // Товч доторх widget
  );
}
