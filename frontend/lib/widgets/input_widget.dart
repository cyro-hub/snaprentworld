import 'package:flutter/material.dart';
import 'package:flutter_intl_phone_field/countries.dart';
import 'package:flutter_intl_phone_field/flutter_intl_phone_field.dart';
import 'package:flutter_intl_phone_field/phone_number.dart';

Widget autoCompleteTextField({
  required TextEditingController controller,
  required List<String> options,
  required String label,
  IconData? icon,
  Widget? suffixIcon,
  String? Function(String?)? validator,
  TextInputType keyboardType = TextInputType.text,
  Color borderColor = Colors.grey,
  Color focusedBorderColor = Colors.indigo,
  String? hintText,
  ValueChanged<String>? onChanged,
}) {
  const borderRadius = 12.0;
  const iconColor = Colors.indigo;

  return Autocomplete<String>(
    optionsBuilder: (TextEditingValue textEditingValue) {
      // If the input is empty, return all options
      if (textEditingValue.text.isEmpty) {
        return options;
      }

      // Filter options based on input
      return options.where(
        (option) =>
            option.toLowerCase().contains(textEditingValue.text.toLowerCase()),
      );
    },
    onSelected: (value) {
      controller.text = value; // Update the TextEditingController
      if (onChanged != null) onChanged(value);
    },
    fieldViewBuilder: (context, textController, focusNode, onFieldSubmitted) {
      return TextFormField(
        controller: controller,
        focusNode: focusNode,
        keyboardType: keyboardType,
        onChanged: onChanged,
        decoration: InputDecoration(
          labelText: label,
          hintText: hintText ?? "",
          prefixIcon: icon != null ? Icon(icon, color: iconColor) : null,
          suffixIcon: suffixIcon,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(borderRadius),
            borderSide: BorderSide(color: borderColor),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(borderRadius),
            borderSide: BorderSide(color: borderColor),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(borderRadius),
            borderSide: BorderSide(color: focusedBorderColor, width: 2),
          ),
        ),
        validator: validator,
      );
    },
    optionsViewBuilder:
        (context, AutocompleteOnSelected<String> onSelected, options) {
          return Material(
            elevation: 4,
            child: ListView.builder(
              padding: EdgeInsets.zero,
              shrinkWrap: true,
              itemCount: options.length,
              itemBuilder: (context, index) {
                final option = options.elementAt(index);
                return ListTile(
                  title: Text(option),
                  onTap: () => onSelected(option),
                );
              },
            ),
          );
        },
  );
}

Widget textField({
  required TextEditingController controller,
  required String label,
  IconData? icon,
  bool obscure = false,
  Widget? suffixIcon,
  String? Function(String?)? validator,
  int maxLines = 1,
  TextInputType keyboardType = TextInputType.text, // added keyboardType
  Color borderColor = Colors.grey,
  Color focusedBorderColor = Colors.indigo,
  String? hintText,
  ValueChanged<String>? onChanged,
}) {
  const borderRadius = 12.0;
  const iconColor = Colors.indigo;

  return TextFormField(
    controller: controller,
    obscureText: obscure,
    maxLines: maxLines,
    keyboardType: keyboardType,
    onChanged: onChanged,
    decoration: InputDecoration(
      labelText: label,
      hintText: hintText ?? "",
      prefixIcon: icon != null ? Icon(icon, color: iconColor) : null,
      suffixIcon: suffixIcon,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(borderRadius),
        borderSide: BorderSide(color: borderColor),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(borderRadius),
        borderSide: BorderSide(color: borderColor),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(borderRadius),
        borderSide: BorderSide(color: focusedBorderColor, width: 2),
      ),
    ),
    validator: validator,
  );
}

Widget phoneField({
  required TextEditingController controller,
  required String label,
  IconData? icon,
  bool obscure = false,
  Widget? suffixIcon,
  String? Function(String?)? validator,
  ValueChanged<Country>? onCountryChange,
  ValueChanged<PhoneNumber>? onChanged,
  int maxLines = 1,
  TextInputType keyboardType = TextInputType.text,
  Color borderColor = Colors.grey,
  Color focusedBorderColor = Colors.indigo,
  String? hintText,
  required String lang,
}) {
  const borderRadius = 12.0;
  const iconColor = Colors.indigo;

  return IntlPhoneField(
    controller: controller,
    decoration: InputDecoration(
      labelText: label,
      hintText: hintText ?? "",
      prefixIcon: icon != null ? Icon(icon, color: iconColor) : null,
      suffixIcon: suffixIcon,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(borderRadius),
        borderSide: BorderSide(color: borderColor),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(borderRadius),
        borderSide: BorderSide(color: borderColor),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(borderRadius),
        borderSide: BorderSide(color: focusedBorderColor, width: 2),
      ),
    ),
    languageCode: lang,
    onCountryChanged: onCountryChange,
    onChanged: onChanged,
  );
}

Widget dropdownField({
  required String? value,
  required String label,
  required List<DropdownMenuItem<String>> items,
  required void Function(String?) onChanged,
  String? Function(String?)? validator,
  Color borderColor = Colors.grey,
  Color focusedBorderColor = Colors.indigo,
}) {
  const borderRadius = 12.0;

  return DropdownButtonFormField<String>(
    value: value,
    items: items,
    onChanged: onChanged,
    validator: validator,
    decoration: InputDecoration(
      labelText: label,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(borderRadius),
        borderSide: BorderSide(color: borderColor),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(borderRadius),
        borderSide: BorderSide(color: borderColor),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(borderRadius),
        borderSide: BorderSide(color: focusedBorderColor, width: 2),
      ),
    ),
  );
}

Widget buildFilterDropdown(String? title, Widget dropdown) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (title != null) ...[
          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.indigo,
            ),
          ),
          const SizedBox(height: 8),
        ],
        const SizedBox(height: 8),
        dropdown,
      ],
    ),
  );
}

Widget buildTextAndWidget({
  required String label,
  Widget? trailing,
  VoidCallback? onTap,
}) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            label,
            style: const TextStyle(fontSize: 16, color: Colors.black87),
          ),
        ),
        if (trailing != null) trailing,
        if (onTap != null)
          IconButton(
            icon: const Icon(Icons.arrow_forward_ios, size: 16),
            onPressed: onTap,
          ),
      ],
    ),
  );
}
