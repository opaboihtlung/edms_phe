import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:sms_autofill/sms_autofill.dart';
import '../controllers/UserController.dart';
import '../models/UserModel.dart';
import 'UserPage.dart';

class OtpPage extends StatefulWidget {
  final String phone;
  OtpPage({required this.phone});

  @override
  _OtpPageState createState() => _OtpPageState();
}

class _OtpPageState extends State<OtpPage> with CodeAutoFill {
  final UserController _userController = UserController();
  bool _isLoading = false;
  bool _canResend = false;
  int _resendSeconds = 30;
  Timer? _timer;

  final int otpLength = 4;
  List<String> _otp = ["", "", "", ""];
  List<FocusNode> _focusNodes = [];
  List<TextEditingController> _controllers = [];

  @override
  void initState() {
    super.initState();
    for (int i = 0; i < otpLength; i++) {
      _focusNodes.add(FocusNode());
      _controllers.add(TextEditingController());
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _focusNodes[0].requestFocus());
    _startResendTimer();
    listenForCode();
  }

  @override
  void codeUpdated() {
    if (code != null && code!.length == otpLength) {
      for (int i = 0; i < otpLength; i++) {
        _controllers[i].text = code![i];
        _otp[i] = code![i];
      }
      _focusNodes[otpLength - 1].unfocus();
      verifyOtp();
    }
  }

  void _startResendTimer() {
    _canResend = false;
    _resendSeconds = 30;
    _timer?.cancel();
    _timer = Timer.periodic(Duration(seconds: 1), (timer) {
      setState(() {
        if (_resendSeconds > 0) _resendSeconds--;
        else {
          _canResend = true;
          timer.cancel();
        }
      });
    });
  }

  Future<void> resendOtp() async {
    if (!_canResend) return;

    setState(() => _isLoading = true);
    try {
      final response = await http.post(
        Uri.parse('https://staging.egovmz.in/api/bio/send-otp'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'userId': widget.phone}),
      );

      final data = jsonDecode(response.body);

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(data['message'] ?? 'OTP sent')));

      _otp = ["", "", "", ""];
      for (var c in _controllers) c.clear();
      _focusNodes[0].requestFocus();
      _startResendTimer();
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Network error: $e')));
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> verifyOtp() async {
  String otp = _otp.join();
  if (otp.length < otpLength) return;

  setState(() => _isLoading = true);

  try {
    // 1️⃣ Verify OTP
    final verifyResponse = await http.post(
      Uri.parse('https://staging.egovmz.in/api/bio/verify-otp'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'userId': widget.phone, 'otp': otp}),
    );

    final verifyData = jsonDecode(verifyResponse.body);

    if (verifyResponse.statusCode == 200 && verifyData['status'] == 200) {
      // 2️⃣ Fetch full user bio
      final userResponse = await http.get(
        Uri.parse('https://staging.egovmz.in/api/bio/show/${widget.phone}'),
      );

      final userData = jsonDecode(userResponse.body);
      if (userResponse.statusCode == 200 && userData['status'] == 200) {
        // 3️⃣ Populate UserController with full user data
        _userController.user = User.fromJson(userData['data']);

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(verifyData['message'])),
        );

        // 4️⃣ Navigate to UserPage
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => UserPage(controller: _userController),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(userData['message'] ?? 'Failed to fetch user data')),
        );
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(verifyData['message'] ?? 'Invalid OTP')),
      );
    }
  } catch (e) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('Network error: $e')));
  } finally {
    setState(() => _isLoading = false);
  }
}


  Future<void> pasteOtpFromClipboard() async {
    ClipboardData? clipboardData = await Clipboard.getData('text/plain');
    if (clipboardData != null) {
      String clipboardText = clipboardData.text!.trim();
      if (RegExp(r'^\d{4}$').hasMatch(clipboardText)) {
        for (int i = 0; i < otpLength; i++) {
          _controllers[i].text = clipboardText[i];
          _otp[i] = clipboardText[i];
        }
        _focusNodes[otpLength - 1].unfocus();
        verifyOtp();
      }
    }
  }

  Widget _buildOtpBox(int index) {
    bool isFocused = _focusNodes[index].hasFocus;
    return AnimatedContainer(
      duration: Duration(milliseconds: 250),
      width: 60,
      height: 60,
      margin: EdgeInsets.symmetric(horizontal: 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isFocused ? Colors.orangeAccent : Colors.grey.shade400,
          width: isFocused ? 3 : 1.5,
        ),
        boxShadow: isFocused
            ? [BoxShadow(color: Colors.orangeAccent.withOpacity(0.5), blurRadius: 8, offset: Offset(0, 4))]
            : [],
      ),
      child: TextField(
        controller: _controllers[index],
        focusNode: _focusNodes[index],
        keyboardType: TextInputType.number,
        textAlign: TextAlign.center,
        maxLength: 1,
        style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        decoration: InputDecoration(counterText: '', border: InputBorder.none),
        onChanged: (value) {
          if (value.isNotEmpty) {
            _otp[index] = value;
            if (index + 1 != otpLength) _focusNodes[index + 1].requestFocus();
            else {
              _focusNodes[index].unfocus();
              verifyOtp();
            }
          } else {
            _otp[index] = "";
            if (index > 0) _focusNodes[index - 1].requestFocus();
          }
          setState(() {});
        },
      ),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    for (var f in _focusNodes) f.dispose();
    for (var c in _controllers) c.dispose();
    cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedContainer(
        duration: Duration(seconds: 2),
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF2196F3), Color(0xFF90CAF9)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text("Verify OTP",
                    style: GoogleFonts.poppins(
                        fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white)),
                SizedBox(height: 8),
                Text("OTP sent to ${widget.phone}",
                    textAlign: TextAlign.center,
                    style: GoogleFonts.roboto(fontSize: 15, color: Colors.white70)),
                SizedBox(height: 40),
                Card(
                  elevation: 10,
                  color: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(otpLength, (index) => _buildOtpBox(index)),
                        ),
                        SizedBox(height: 12),
                        TextButton.icon(
                          onPressed: _isLoading ? null : pasteOtpFromClipboard,
                          icon: Icon(Icons.content_paste, color: Colors.orangeAccent),
                          label: Text("Paste OTP", style: TextStyle(color: Colors.orangeAccent)),
                        ),
                        SizedBox(height: 20),
                        SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: ElevatedButton(
                            onPressed: _isLoading ? null : verifyOtp,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Color(0xFF0072CE),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            child: _isLoading
                                ? CircularProgressIndicator(color: Colors.white)
                                : Text("Verify OTP", style: TextStyle(color: Colors.white, fontSize: 16)),
                          ),
                        ),
                        SizedBox(height: 10),
                        TextButton(
                          onPressed: _canResend && !_isLoading ? resendOtp : null,
                          child: Text(
                            _canResend ? "Resend OTP" : "Resend OTP in $_resendSeconds s",
                            style: TextStyle(color: Colors.white),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
