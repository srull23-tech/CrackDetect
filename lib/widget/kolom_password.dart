import 'package:flutter/material.dart';

class KolomPassword extends StatefulWidget {
  final TextEditingController controller;
  final String label;
  final FormFieldValidator<String> validator;
  const KolomPassword({
    super.key,
    required this.controller,
    required this.label,
    required this.validator,
  });

  @override
  State<KolomPassword> createState() => _KolomPasswordState();
}

class _KolomPasswordState extends State<KolomPassword> {
  bool _sembunyi = true;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: widget.controller,
      obscureText: _sembunyi,
      validator: widget.validator,
      autocorrect: false,
      enableSuggestions: false,
      decoration: InputDecoration(
        labelText: widget.label,
        prefixIcon: const Icon(Icons.lock_outline),
        suffixIcon: IconButton(
          tooltip: _sembunyi ? 'Tampilkan password' : 'Sembunyikan password',
          icon: Icon(_sembunyi ? Icons.visibility_outlined : Icons.visibility_off_outlined),
          onPressed: () => setState(() => _sembunyi = !_sembunyi),
        ),
      ),
    );
  }
}
