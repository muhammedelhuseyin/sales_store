import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
//import 'package:sms_otp_auto_verify/sms_otp_auto_verify.dart'; // لإدارة Firestore

class OTPVerifyScreen extends StatefulWidget {
  final String email; // البريد الإلكتروني للمستخدم

  const OTPVerifyScreen({super.key, required this.email});

  @override
  State<OTPVerifyScreen> createState() => _OTPVerifyScreenState();
}

class _OTPVerifyScreenState extends State<OTPVerifyScreen> {
  final BoxDecoration _pinPutDecoration = BoxDecoration(
    border: Border.all(color: Colors.grey),
    borderRadius: BorderRadius.circular(10.0),
  );

  TextEditingController textEditingController = TextEditingController(text: "");

  Future<void> _verifyOTP() async {
    String enteredOTP = textEditingController.text;

    if (enteredOTP.isEmpty || enteredOTP.length != 4) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter a valid 4-digit code.")),
      );
      return;
    }

    try {
      // تحقق من Firestore
      DocumentSnapshot snapshot = await FirebaseFirestore.instance
          .collection('verificationCodes')
          .doc(widget.email)
          .get();

      if (snapshot.exists) {
        String storedOTP = snapshot['code'];

        if (enteredOTP == storedOTP) {
          // رمز التحقق صحيح
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Verification successful!")),
          );

          // يمكنك الانتقال إلى شاشة النجاح أو متابعة الطلب
          Navigator.pop(context, true); // الرجوع مع النجاح
        } else {
          // رمز التحقق غير صحيح
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Invalid OTP. Please try again.")),
          );
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("No OTP found for this email.")),
        );
      }
    } catch (e) {
      print("Error verifying OTP: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Something went wrong. Please try again.")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.black,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15),
          child: Column(
            children: [
              const SizedBox(height: 10),
              Align(
                alignment: Alignment.topLeft,
                child: const Text(
                  "Enter OTP",
                  style: TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
              ),
              const SizedBox(height: 150),
              const Text(
                "Please enter the OTP code we have sent to your email address.",
                style: TextStyle(fontSize: 15),
              ),
              const SizedBox(height: 50),
              // TextFieldPin(
              //   textController: textEditingController,
              //   autoFocus: false,
              //   codeLength: 4,
              //   alignment: MainAxisAlignment.center,
              //   defaultBoxSize: 60.0,
              //   margin: 10,
              //   selectedBoxSize: 55.0,
              //   textStyle: const TextStyle(fontSize: 16),
              //   defaultDecoration: _pinPutDecoration.copyWith(
              //     border: Border.all(color: Colors.grey),
              //   ),
              //   selectedDecoration: _pinPutDecoration,
              //   onChange: (code) {
              //     setState(() {});
              //   },
              // ),
              const SizedBox(height: 30),
              ElevatedButton(
                onPressed: _verifyOTP, // استدعاء دالة التحقق
                child: const Text(
                  "Verify",
                  style: TextStyle(fontSize: 18, color: Colors.white),
                ),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size.fromHeight(55),
                  backgroundColor: const Color(0xFFEB3022),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
