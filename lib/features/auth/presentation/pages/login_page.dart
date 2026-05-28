import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';

import 'login_page_mobile.dart';
import 'login_page_web.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    if (kIsWeb) {
      return LoginPageWeb();
    }
    return LoginPageMobile();
  }
}
