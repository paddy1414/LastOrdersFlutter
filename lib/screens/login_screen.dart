import 'package:material_ui/material_ui.dart';

import '../data/api_client.dart';
import '../services.dart';
import '../widgets/async_view.dart';
import 'home_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _firstName = TextEditingController();
  final _lastName = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _registering = false;
  bool _busy = false;

  @override
  void dispose() {
    for (final field in [_firstName, _lastName, _email, _password]) {
      field.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy || !_form.currentState!.validate()) return;
    setState(() => _busy = true);
    final session = Services.of(context).session;
    try {
      if (_registering) {
        await session.register(
          firstName: _firstName.text.trim(),
          lastName: _lastName.text.trim(),
          email: _email.text.trim(),
          password: _password.text,
        );
      } else {
        await session.login(_email.text.trim(), _password.text);
      }
    } on ApiException catch (error) {
      if (mounted) showMessage(context, error.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String? _required(String? value) =>
      value == null || value.trim().isEmpty ? 'This field is required' : null;

  String? _validEmail(String? value) =>
      _required(value) ??
      (value!.contains('@') ? null : 'This email address is invalid');

  String? _validPassword(String? value) {
    if (value == null || value.isEmpty) return 'This field is required';
    return _registering && value.length < 8
        ? 'Use at least 8 characters'
        : null;
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Form(
      key: _form,
      child: AutofillGroup(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            const BrandHeader(
              title: 'Last Orders',
              subtitle: 'Find your next local',
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 12,
                children: [
                  if (_registering) ...[
                    TextFormField(
                      key: const Key('firstName'),
                      controller: _firstName,
                      decoration: const InputDecoration(
                        labelText: 'First name',
                      ),
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.givenName],
                      validator: _required,
                    ),
                    TextFormField(
                      key: const Key('lastName'),
                      controller: _lastName,
                      decoration: const InputDecoration(labelText: 'Last name'),
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.familyName],
                      validator: _required,
                    ),
                  ],
                  TextFormField(
                    key: const Key('email'),
                    controller: _email,
                    decoration: const InputDecoration(labelText: 'Email'),
                    keyboardType: TextInputType.emailAddress,
                    autocorrect: false,
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.email],
                    validator: _validEmail,
                  ),
                  TextFormField(
                    key: const Key('password'),
                    controller: _password,
                    decoration: const InputDecoration(labelText: 'Password'),
                    obscureText: true,
                    textInputAction: TextInputAction.done,
                    autofillHints: [
                      _registering
                          ? AutofillHints.newPassword
                          : AutofillHints.password,
                    ],
                    validator: _validPassword,
                    onFieldSubmitted: (_) => _submit(),
                  ),
                  FilledButton(
                    onPressed: _busy ? null : _submit,
                    child: Text(_registering ? 'Create account' : 'Log in'),
                  ),
                  TextButton(
                    onPressed: _busy
                        ? null
                        : () => setState(() => _registering = !_registering),
                    child: Text(
                      _registering
                          ? 'I already have an account'
                          : 'Register a new account',
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
