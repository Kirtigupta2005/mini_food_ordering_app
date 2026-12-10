import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../provider/auth_provider.dart';
import '../utils/app_colors.dart';
import '../utils/validators.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final email = TextEditingController();
  final password = TextEditingController();
  bool hidePassword = true;
  bool loading = false;
  String errorMessage = '';

  Future<void> login() async {
    FocusScope.of(context).unfocus();

    final error = checkEmail(email.text) ?? checkPassword(password.text);
    if (error != null) {
      setState(() {
        errorMessage = error;
      });
      return;
    }

    setState(() {
      loading = true;
      errorMessage = '';
    });

    final auth = context.read<AuthProvider>();
    final loginError = await auth.login(
      email.text.trim().toLowerCase(),
      password.text,
    );

    if (mounted) {
      setState(() {
        loading = false;
        if (loginError != null) {
          errorMessage = loginError;
        }
      });
    }
  }

  void openRegister() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const RegisterScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: SizedBox(
            width: 400,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Icon(
                  Icons.delivery_dining,
                  size: 100,
                  color: AppColors.primary,
                ),
                const Text(
                  'Food Ordering App',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Login to your account',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),
                TextField(
                  controller: email,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Email',
                    prefixIcon: Icon(Icons.email),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: password,
                  obscureText: hidePassword,
                  onSubmitted: (value) {
                    login();
                  },
                  decoration: InputDecoration(
                    labelText: 'Password',
                    prefixIcon: const Icon(Icons.lock),
                    suffixIcon: IconButton(
                      icon: Icon(
                        hidePassword ? Icons.visibility : Icons.visibility_off,
                      ),
                      onPressed: () {
                        setState(() {
                          hidePassword = !hidePassword;
                        });
                      },
                    ),
                  ),
                ),
                if (errorMessage.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Text(
                      errorMessage,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.red),
                    ),
                  ),
                const SizedBox(height: 24),
                SizedBox(
                  height: 50,
                  child: FilledButton(
                    onPressed: loading ? null : login,
                    child: Text(loading ? 'Please wait...' : 'Log in'),
                  ),
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: openRegister,
                  child: const Text('New user? Create an account'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
