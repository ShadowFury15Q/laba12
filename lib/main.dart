import 'package:flutter/material.dart';
import 'package:dio/dio.dart';

void main() {
  runApp(const MyApp());
}

/// Піддомен requestcatcher
const String requestCatcherBaseUrl = 'https://laba12.requestcatcher.com';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Lab 12 Dio Demo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const AuthTabsPage(),
    );
  }
}

class AuthTabsPage extends StatefulWidget {
  const AuthTabsPage({super.key});

  @override
  State<AuthTabsPage> createState() => _AuthTabsPageState();
}

class _AuthTabsPageState extends State<AuthTabsPage>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  final Dio _dio = Dio(BaseOptions(baseUrl: requestCatcherBaseUrl));

  String _lastResponse = '';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  Future<void> _send(
      String endpoint,
      Map<String, dynamic> data,
      ) async {
    try {
      final response = await _dio.post(
        endpoint,
        data: data,
        options: Options(
          headers: {
            'Content-Type': 'application/json',
          },
        ),
      );

      setState(() {
        _lastResponse =
        'STATUS: ${response.statusCode}\n\n${response.data.toString()}';
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Запит на $endpoint надіслано успішно')),
      );
    } catch (e) {
      setState(() {
        _lastResponse = 'Помилка: $e';
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Помилка при надсиланні запиту')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Lab 12 – Dio + RequestCatcher'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Login'),
            Tab(text: 'Sign Up'),
            Tab(text: 'Reset'),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                LoginForm(onSubmit: (data) => _send('/login', data)),
                SignUpForm(onSubmit: (data) => _send('/signup', data)),
                ResetForm(onSubmit: (data) => _send('/reset', data)),
              ],
            ),
          ),
          const Divider(height: 1),
          Container(
            padding: const EdgeInsets.all(12),
            width: double.infinity,
            color: Colors.grey.shade100,
            child: SingleChildScrollView(
              child: Text(
                _lastResponse.isEmpty
                    ? 'Тут буде показана відповідь з requestcatcher'
                    : _lastResponse,
                style: const TextStyle(fontSize: 12),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// -------------------- LOGIN --------------------

class LoginForm extends StatefulWidget {
  final Future<void> Function(Map<String, dynamic>) onSubmit;

  const LoginForm({super.key, required this.onSubmit});

  @override
  State<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<LoginForm> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;

    await widget.onSubmit({
      'type': 'login',
      'email': _email.text,
      'password': _password.text,
      'timestamp': DateTime.now().toIso8601String(),
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: _formKey,
        child: ListView(
          children: [
            const Text(
              'Login form',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _email,
              decoration: const InputDecoration(labelText: 'Email'),
              keyboardType: TextInputType.emailAddress,
              validator: (v) =>
              v == null || v.isEmpty ? 'Введіть email' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _password,
              decoration: const InputDecoration(labelText: 'Password'),
              obscureText: true,
              validator: (v) =>
              v == null || v.isEmpty ? 'Введіть пароль' : null,
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _handleSubmit,
              child: const Text('Login'),
            ),
          ],
        ),
      ),
    );
  }
}

/// -------------------- SIGN UP --------------------

class SignUpForm extends StatefulWidget {
  final Future<void> Function(Map<String, dynamic>) onSubmit;

  const SignUpForm({super.key, required this.onSubmit});

  @override
  State<SignUpForm> createState() => _SignUpFormState();
}

class _SignUpFormState extends State<SignUpForm> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _name = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _name.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;

    await widget.onSubmit({
      'type': 'signup',
      'name': _name.text,
      'email': _email.text,
      'password': _password.text,
      'timestamp': DateTime.now().toIso8601String(),
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: _formKey,
        child: ListView(
          children: [
            const Text(
              'Sign up form',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _name,
              decoration: const InputDecoration(labelText: 'Full name'),
              validator: (v) =>
              v == null || v.isEmpty ? 'Введіть імʼя' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _email,
              decoration: const InputDecoration(labelText: 'Email'),
              keyboardType: TextInputType.emailAddress,
              validator: (v) =>
              v == null || v.isEmpty ? 'Введіть email' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _password,
              decoration: const InputDecoration(labelText: 'Password'),
              obscureText: true,
              validator: (v) =>
              v == null || v.isEmpty ? 'Введіть пароль' : null,
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _handleSubmit,
              child: const Text('Sign up'),
            ),
          ],
        ),
      ),
    );
  }
}

/// -------------------- RESET PASSWORD --------------------

class ResetForm extends StatefulWidget {
  final Future<void> Function(Map<String, dynamic>) onSubmit;

  const ResetForm({super.key, required this.onSubmit});

  @override
  State<ResetForm> createState() => _ResetFormState();
}

class _ResetFormState extends State<ResetForm> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;

    await widget.onSubmit({
      'type': 'reset',
      'email': _email.text,
      'timestamp': DateTime.now().toIso8601String(),
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: _formKey,
        child: ListView(
          children: [
            const Text(
              'Reset password form',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _email,
              decoration: const InputDecoration(labelText: 'Email'),
              keyboardType: TextInputType.emailAddress,
              validator: (v) =>
              v == null || v.isEmpty ? 'Введіть email' : null,
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _handleSubmit,
              child: const Text('Reset'),
            ),
          ],
        ),
      ),
    );
  }
}
