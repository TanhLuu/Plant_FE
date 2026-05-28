import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';

import 'register_page_mobile.dart';
import 'register_page_web.dart';

class RegisterPage extends StatelessWidget {
  const RegisterPage({super.key});

  @override
  Widget build(BuildContext context) {
    if (kIsWeb) {
      return RegisterPageWeb();
    }
    return RegisterPageMobile();
  }
}
