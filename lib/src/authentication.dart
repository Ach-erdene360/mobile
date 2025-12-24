// Copyright 2022 The Flutter Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

// Flutter Material Design
import 'package:flutter/material.dart';
// GoRouter - Navigation
import 'package:go_router/go_router.dart';

// Widgets - StyledButton гэх мэт
import 'widgets.dart';

// AuthFunc class - Authentication функцүүд харуулах widget
// StatelessWidget - State байхгүй widget
class AuthFunc extends StatelessWidget {
  // Constructor
  // [loggedIn] - Нэвтэрсэн эсэх (required)
  // [signOut] - Гарах функц (required)
  const AuthFunc({super.key, required this.loggedIn, required this.signOut});

  // Нэвтэрсэн эсэх (final = утга нэг л удаа өгөгдөнө)
  final bool loggedIn;
  // Гарах функц (void Function() = параметргүй, утга буцаахгүй)
  final void Function() signOut;

  // build method - Widget tree бүтээх
  @override
  Widget build(BuildContext context) {
    // Row - Хэвтээ чиглэлд widget-ууд байрлуулах
    return Row(
      children: [
        // Padding - Зүүн талд padding
        Padding(
          padding: const EdgeInsets.only(left: 24, bottom: 8), // Зүүн талд 24px, доод талд 8px
          // StyledButton - Загварлагдсан товч
          child: StyledButton(
            onPressed: () {
              // Нэвтэрээгүй бол нэвтрэх дэлгэц рүү, нэвтэрсэн бол гарах
              !loggedIn ? context.push('/sign-in') : signOut();
            },
            // Текст: нэвтэрээгүй бол 'RSVP', нэвтэрсэн бол 'Logout'
            child: !loggedIn ? const Text('RSVP') : const Text('Logout'),
          ),
        ),
        // Visibility - loggedIn байвал харуулах
        Visibility(
          visible: loggedIn, // Нэвтэрсэн бол харагдана
          child: Padding(
            padding: const EdgeInsets.only(left: 24, bottom: 8), // Зүүн талд 24px, доод талд 8px
            // StyledButton - Профайл товч
            child: StyledButton(
              onPressed: () {
                // Профайл дэлгэц рүү шилжих
                context.push('/profile');
              },
              child: const Text('Profile'), // 'Profile' текст
            ),
          ),
        ),
      ],
    );
  }
}
