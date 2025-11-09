import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:sales_store/screens/login_screen.dart';
import 'package:sales_store/screens/navigation_screen.dart';
import 'package:sales_store/screens/onboarding_screen.dart';
import 'package:sales_store/screens/splash_screen.dart';


void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(); // تأكد من إعداد Firebase
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ECommerce Shopping',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: Color(0xFFDB3022),
      ),
      home:AuthWrapper (), // شاشة لتحديد ما إذا كان المستخدم مسجلاً أم لا AuthWrapper
       routes: {
        '/login': (context) => LoginScreen(), // تعريف المسار لشاشة تسجيل الدخول
      
      },
    
    );
  }
}


class AuthWrapper extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        // Kullanıcı giriş yaptıysa, ana ekrana geçiş yap
        if (snapshot.connectionState == ConnectionState.active) {
          final user = snapshot.data;
          if (user == null) {
            return SplashScreen(); // Giriş ekranı
          } else {
            return NavigationScreen(); // Giriş yapıldıktan sonra ana ekran
          }
        }
        // Kimlik doğrulama durumu beklenirken yükleme ekranı göster
        return Scaffold(
          body: Center(
            child: CircularProgressIndicator(),
          ),
        );
      },
    );
  }
}

