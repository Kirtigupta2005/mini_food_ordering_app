import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../provider/auth_provider.dart';
import '../utils/show_message.dart';
import '../utils/validators.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final formKey = GlobalKey<FormState>();
  final name = TextEditingController();
  final email = TextEditingController();
  final mobile = TextEditingController();
  final password = TextEditingController();
  bool loading = false;

  Future<void> register() async {
    if (!formKey.currentState!.validate()) return;

    setState(() {
      loading = true;
    });

    final auth = context.read<AuthProvider>();
    final error = await auth.register(
      name.text.trim(),
      email.text.trim().toLowerCase(),
      mobile.text.trim(),
      password.text,
    );

    if (!mounted) return;
    setState(() {
      loading = false;
    });

    if (error != null) {
      showMessage(error);
    } else {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Register')),
      body: Form(
        key: formKey,
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            TextFormField(
              controller: name,
              validator: checkRequired,
              decoration: const InputDecoration(labelText: 'Name'),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: email,
              validator: checkEmail,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(labelText: 'Email'),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: mobile,
              validator: checkMobile,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: 'Mobile number'),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: password,
              validator: checkPassword,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Password'),
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: loading ? null : register,
              child: Text(loading ? 'Please wait...' : 'Register'),
            ),
          ],
        ),
      ),
    );
  }
}
