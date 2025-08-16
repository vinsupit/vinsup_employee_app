import 'package:flutter/material.dart';
import 'package:vinsup_infotech/app/app_theme.dart';


class AuthField extends StatefulWidget {
  final String labeltext;
  final TextEditingController controller;
  final TextInputType keyboardType;
  final IconData? prefixIcon;
  final bool obscureText;
  final FormFieldValidator validator;

  const AuthField({
    Key? key,
    required this.controller,
    required this.keyboardType,
    this.prefixIcon,
    this.obscureText = false,
    required this.labeltext, required this.validator,
  }) : super(key: key);

  @override
  State<AuthField> createState() => _AuthFieldState();
}

class _AuthFieldState extends State<AuthField> {
  late bool _isObscured;

  @override
  void initState() {
    super.initState();
    _isObscured = widget.obscureText;
  }

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      style: VinsupTheme.bodyMedium(Colors.black, FontWeight.bold),
      controller: widget.controller,
      keyboardType: widget.keyboardType,
      obscureText: _isObscured,
      decoration: InputDecoration(
        contentPadding: EdgeInsets.symmetric(horizontal: 10,vertical: 10),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide:  BorderSide(color: VinsupTheme.primaryColor,width: 2),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide:  BorderSide(color:VinsupTheme.primaryColor,width: 2),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide:  BorderSide(color: VinsupTheme.primaryColor,width: 2),
        ),
        prefixIcon: widget.prefixIcon != null ? Icon(widget.prefixIcon,color: VinsupTheme.primaryColor,) : null,
        suffixIcon: widget.obscureText
            ? IconButton(
          icon: Icon(
            _isObscured ? Icons.visibility : Icons.visibility_off,size: 20,color:VinsupTheme.primaryColor,
          ),
          onPressed: () {
            setState(() {
              _isObscured = !_isObscured;
            });
          },
        )
            : null,
        labelStyle: VinsupTheme.labelLarge(Colors.black, FontWeight.bold),
        labelText: widget.labeltext,
      ),
    );
  }
}
