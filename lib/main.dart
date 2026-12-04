// Lab L3 · registration form.
//
// Event flow:
//   onPressed → _register() → validate() → every validator
//     invalid: red messages under the fields
//     valid:   (Step 5) setState(_count++), SnackBar, clear
import 'package:flutter/material.dart';

import 'validators.dart';

void main() => runApp(const RegisterApp());

class RegisterApp extends StatelessWidget {
  const RegisterApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(title: 'Lab L3', home: RegisterPage());
  }
}

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _id = TextEditingController();
  final _email = TextEditingController();
  final _year = TextEditingController();
  int _count = 0; // registrations so far

  @override
  void dispose() {
    for (final c in [_name, _id, _email, _year]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Lab L3 · 67113514')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _name,
              decoration: const InputDecoration(labelText: 'Name'),
              validator: validateName,
            ),
            TextFormField(
              controller: _id,
              decoration: const InputDecoration(labelText: 'Student ID'),
              keyboardType: TextInputType.number,
              validator: validateStudentId,
            ),
            TextFormField(
              controller: _email,
              decoration: const InputDecoration(labelText: 'Email'),
              keyboardType: TextInputType.emailAddress,
              validator: validateEmail,
            ),
            TextFormField(
              controller: _year,
              decoration: const InputDecoration(labelText: 'Year'),
              keyboardType: TextInputType.number,
              validator: validateYear,
            ),
            const SizedBox(height: 16),
            FilledButton(
              // Step 5 replaces this with _register
              onPressed: () => _formKey.currentState!.validate(),
              child: const Text('Register'),
            ),
            const SizedBox(height: 16),
            Text('Registered: $_count'),
          ],
        ),
      ),
    );
  }
}
