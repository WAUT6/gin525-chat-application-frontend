import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/app_state.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _loginFormKey = GlobalKey<FormState>();
  final _registerFormKey = GlobalKey<FormState>();
  late final TextEditingController _baseUrlController;
  late final TextEditingController _loginUserController;
  final TextEditingController _loginPasswordController =
      TextEditingController();
  final TextEditingController _registerUserController = TextEditingController();
  final TextEditingController _registerPasswordController =
      TextEditingController();

  @override
  void initState() {
    super.initState();
    final state = context.read<AppState>();
    _baseUrlController = TextEditingController(text: state.apiBaseUrl);
    _loginUserController = TextEditingController(
      text: state.lastUsername ?? '',
    );
  }

  @override
  void dispose() {
    _baseUrlController.dispose();
    _loginUserController.dispose();
    _loginPasswordController.dispose();
    _registerUserController.dispose();
    _registerPasswordController.dispose();
    super.dispose();
  }

  Future<void> _submit({required bool isLogin}) async {
    final state = context.read<AppState>();
    final formKey = isLogin ? _loginFormKey : _registerFormKey;
    if (!formKey.currentState!.validate()) {
      return;
    }
    state.updateBaseUrl(_baseUrlController.text);
    try {
      if (isLogin) {
        await state.login(
          _loginUserController.text.trim(),
          _loginPasswordController.text,
        );
      } else {
        await state.register(
          _registerUserController.text.trim(),
          _registerPasswordController.text,
        );
      }
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.toString())));
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final busy = appState.authenticating;

    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Card(
            margin: const EdgeInsets.all(24),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Secure Chat',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _baseUrlController,
                    decoration: const InputDecoration(
                      labelText: 'API base URL',
                      helperText: 'Use 10.0.2.2 for Android emulator',
                    ),
                  ),
                  const SizedBox(height: 16),
                  DefaultTabController(
                    length: 2,
                    child: SizedBox(
                      height: 320,
                      child: Column(
                        children: [
                          const TabBar(
                            tabs: [Tab(text: 'Login'), Tab(text: 'Register')],
                          ),
                          Expanded(
                            child: TabBarView(
                              children: [
                                _buildLoginForm(busy),
                                _buildRegisterForm(busy),
                              ],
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
      ),
    );
  }

  Widget _buildLoginForm(bool busy) {
    return Form(
      key: _loginFormKey,
      child: Column(
        children: [
          TextFormField(
            controller: _loginUserController,
            decoration: const InputDecoration(labelText: 'Username'),
            validator:
                (value) =>
                    (value == null || value.isEmpty) ? 'Enter username' : null,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _loginPasswordController,
            decoration: const InputDecoration(labelText: 'Password'),
            obscureText: true,
            validator:
                (value) =>
                    (value == null || value.length < 8)
                        ? 'Minimum 8 characters'
                        : null,
          ),
          const Spacer(),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: busy ? null : () => _submit(isLogin: true),
              child:
                  busy
                      ? const CircularProgressIndicator()
                      : const Text('Login'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRegisterForm(bool busy) {
    return Form(
      key: _registerFormKey,
      child: Column(
        children: [
          TextFormField(
            controller: _registerUserController,
            decoration: const InputDecoration(labelText: 'Username'),
            validator:
                (value) =>
                    (value == null || value.isEmpty) ? 'Enter username' : null,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _registerPasswordController,
            decoration: const InputDecoration(labelText: 'Password'),
            obscureText: true,
            validator:
                (value) =>
                    (value == null || value.length < 8)
                        ? 'Minimum 8 characters'
                        : null,
          ),
          const Spacer(),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: busy ? null : () => _submit(isLogin: false),
              child:
                  busy
                      ? const CircularProgressIndicator()
                      : const Text('Register & Login'),
            ),
          ),
        ],
      ),
    );
  }
}
