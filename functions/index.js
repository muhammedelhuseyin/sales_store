// استيراد المكتبات اللازمة من Firebase Functions و Firebase Admin
const functions = require("firebase-functions/v2");
const admin = require("firebase-admin");
const nodemailer = require("nodemailer");

// تهيئة Firebase Admin
admin.initializeApp();

// إعداد SMTP (مثل Gmail أو خدمة SendGrid)
const emailUser = functions.config().email.user;
const emailPass = functions.config().email.pass;

const transporter = nodemailer.createTransport({
  service: "gmail",
  auth: {
    user: emailUser,
    pass: emailPass,
  },
});

// دالة لإرسال رمز التحقق إلى البريد الإلكتروني
exports.sendVerificationEmail = functions.https.onCall(async (data, context) => {
  const email = data.email; // البريد الإلكتروني الذي أرسله التطبيق
  
  // التحقق من صحة البريد الإلكتروني
  if (!email || !/\S+@\S+\.\S+/.test(email)) {
    return { success: false, error: "Invalid email format." };
  }

  const verificationCode = Math.floor(100000 + Math.random() * 900000); // توليد رمز عشوائي

  try {
    // إرسال الرمز عبر البريد الإلكتروني
    await transporter.sendMail({
      from: emailUser,
      to: email,
      subject: "Your Order Confirmation Code",
      text: `Your verification code is: ${verificationCode}`,
    });

    // تخزين الرمز في Firestore
    await admin.firestore().collection("verificationCodes").doc(email).set({
      code: verificationCode,
      timestamp: admin.firestore.FieldValue.serverTimestamp(),
    });

    return { success: true }; // إرجاع استجابة ناجحة للتطبيق
  } catch (error) {
    console.error("Error sending email:", error);
    return { success: false, error: error.message }; // إرجاع الخطأ
  }
});