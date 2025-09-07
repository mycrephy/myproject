import 'package:flutter/material.dart';
import 'package:galleria_app/screens/home_screen.dart';
import 'home_screen.dart';  // นำเข้า HomePage
import 'signup_screen.dart';  // นำเข้า SignUpPage

class SignInPage extends StatelessWidget {
  // ตัวควบคุม TextEditingController สำหรับ email และ password
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,  // กำหนดพื้นหลังเป็นสีขาว
      appBar: AppBar(
        backgroundColor: Colors.black,  // เปลี่ยนสีของ AppBar ให้เป็นสีดำ
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Center(  // จัดตำแหน่งเนื้อหากลางหน้าจอ
          child: SingleChildScrollView(  // ให้ Scroll View หากหน้าจอเล็ก
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // เพิ่มรูปภาพโปรไฟล์
                _buildProfileImage(),
                const SizedBox(height: 30),
                
                // ปรับหัวข้อ Sign In ให้สวยและเด่น
                _buildHeaderText("Log into your account"),
                const SizedBox(height: 30),
                
                // ช่องกรอกข้อมูล - Email
                _buildTextField(
                  controller: _emailController,
                  label: 'Email',
                  icon: Icons.email,
                  obscureText: false,
                ),
                const SizedBox(height: 20),
                
                // ช่องกรอกข้อมูล - Password
                _buildTextField(
                  controller: _passwordController,
                  label: 'Password',
                  icon: Icons.lock,
                  obscureText: true,
                ),
                const SizedBox(height: 30),

                // ข้อตกลง - Checkbox
                Row(
                  children: [
                    Checkbox(
                      value: true,
                      onChanged: (bool? value) {},
                      activeColor: Colors.black,
                    ),
                    const Text(
                      "Remember me",
                      style: TextStyle(color: Colors.black),
                    ),
                  ],
                ),
                const SizedBox(height: 30),

                // ปุ่ม Log In
                _buildButton(
                  text: 'Log In',
                  onPressed: () {
                    // เมื่อกดปุ่ม Log In ไปหน้า Home
                    _handleLogin(context);
                  },
                ),
                const SizedBox(height: 16),

                // ปุ่มไปหน้า Sign Up
                _buildTextButton(
                  text: 'Don’t have an account? Sign Up',
                  onPressed: () {
                    // ใช้ Navigator.push เพื่อไปหน้า Sign Up
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => SignUpPage()),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: Container(
        color: Colors.black,  // สีของแถบเป็นสีดำ
        height: 60,  // ความสูงของแถบ
        child: Center(
          child: Text(
            '© 2024 Your Company',  // ข้อความลิขสิทธิ์
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }
  // ฟังก์ชั่นที่ใช้สร้างช่องกรอกข้อมูล
  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    required bool obscureText,
  }) {
    return TextField(
      controller: controller,
      obscureText: obscureText,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        prefixIcon: Icon(icon, color: Colors.black),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Colors.black, width: 1.5),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Colors.black, width: 1.5),
        ),
      ),
    );
  }

  // ปุ่ม Log In
  Widget _buildButton({required String text, required VoidCallback onPressed}) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.black,
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(30),
        ),
        shadowColor: Colors.black,
        elevation: 5,
      ),
      child: Text(
        text,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
      ),
    );
  }

  // ปุ่ม TextButton สำหรับไปหน้า Sign Up
  Widget _buildTextButton({required String text, required VoidCallback onPressed}) {
    return TextButton(
      onPressed: onPressed,
      child: Text(
        text,
        style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
      ),
    );
  }

  // เพิ่มรูปภาพโปรไฟล์ที่ด้านบน
  Widget _buildProfileImage() {
    return Center(
      child: ClipOval(
        child: Image.asset(
          'assets/images/photo2.png', // ใช้ path ของรูปภาพที่คุณต้องการ
          width: 220,
          height: 220,
          fit: BoxFit.cover,
        ),
      ),
    );
  }

  // ปรับหัวข้อ Log into your account ให้สวยและเด่น
  Widget _buildHeaderText(String text) {
    return Text(
      text,
      textAlign: TextAlign.center,
      style: TextStyle(
        fontSize: 32,  // ขนาดฟอนต์ใหญ่ขึ้น
        fontWeight: FontWeight.bold,  // ข้อความหนาขึ้น
        color: Colors.black,
        shadows: [
          Shadow(
            blurRadius: 10,
            color: Colors.black.withOpacity(0.5),
            offset: const Offset(0, 4),
          ),
        ],
      ),
    );
  }

  // ฟังก์ชั่นตรวจสอบการเข้าสู่ระบบ
  void _handleLogin(BuildContext context) {
    String email = _emailController.text;
    String password = _passwordController.text;

    // ทำการตรวจสอบ email และ password (ที่นี่ใช้แค่ตัวอย่าง)
    if (email.isNotEmpty && password.isNotEmpty) {
      // ถ้าผู้ใช้กรอกข้อมูลถูกต้อง นำไปหน้า Home
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => HomeScreen()),
      );
    } else {
      // ถ้าข้อมูลไม่ครบ หรือไม่ถูกต้อง ให้แสดงข้อความเตือน
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill in all fields')),
      );
    }
  }
}
