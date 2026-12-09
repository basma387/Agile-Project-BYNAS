import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../theme/colors.dart';

/// Reusable field widget: label + text field
/// : Name, Job title, Country, Password, DOB, ...
class LabeledField extends StatefulWidget {
  final String label;
  final String hint;
  final TextEditingController? controller;
  final bool obscure;
  final bool showVisibilityToggle;
  final int maxLines;
  final TextInputType keyboardType;
  final VoidCallback? onTap;
  final bool readOnly;

  const LabeledField({
    super.key,
    required this.label,
    required this.hint,
    this.controller,
    this.obscure = false,
    this.showVisibilityToggle = false,
    this.maxLines = 1,
    this.keyboardType = TextInputType.text,
    this.onTap,
    this.readOnly = false,
  });

  @override
  State<LabeledField> createState() => _LabeledFieldState();
}

class _LabeledFieldState extends State<LabeledField> {
  late bool _isObscured;

  @override
  void initState() {
    super.initState();
    _isObscured = widget.obscure;
  }

  @override
  void didUpdateWidget(covariant LabeledField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.obscure != widget.obscure) {
      _isObscured = widget.obscure;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 6),
            child: Text(
              widget.label,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: Colors.black,
              ),
            ),
          ),
          TextField(
            controller: widget.controller,
            obscureText: widget.showVisibilityToggle ? _isObscured : widget.obscure,
            maxLines: widget.maxLines,
            keyboardType: widget.keyboardType,
            readOnly: widget.readOnly,
            onTap: widget.onTap,
            style: const TextStyle(
              fontSize: 14,
              color: Colors.black87,
            ),
            decoration: InputDecoration(
              hintText: widget.hint,
              hintStyle: const TextStyle(
                fontSize: 13,
                color: Colors.grey,
              ),
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 12,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: Colors.black),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: Colors.black),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(
                  color: Colors.black,
                  width: 1.5,
                ),
              ),
              suffixIcon: widget.showVisibilityToggle
                  ? IconButton(
                icon: Icon(
                  _isObscured ? Icons.visibility_off : Icons.visibility,
                  color: Colors.black87,
                ),
                onPressed: () {
                  setState(() => _isObscured = !_isObscured);
                },
              )
                  : null,
            ),
          ),
        ],
      ),
    );
  }
}

/// CV upload bar widget (PDF / DOC / DOCX)
class CvUploadField extends StatelessWidget {
  /// The picked file itself (has .name, .path, .bytes, .size, .extension)
  final PlatformFile? file;
  final ValueChanged<PlatformFile?> onPicked;

  const CvUploadField({
    super.key,
    required this.file,
    required this.onPicked,
  });

  Future<void> _pick() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'doc', 'docx'],
      withData: true, // loads the file bytes into memory too
    );
    if (result != null) onPicked(result.files.single);
  }

  @override
  Widget build(BuildContext context) {
    final hasFile = file != null;
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(left: 4, bottom: 6),
            child: Text(
              'CV (optional)',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: Colors.black,
              ),
            ),
          ),
          InkWell(
            onTap: _pick,
            borderRadius: BorderRadius.circular(10),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.black),
              ),
              child: Row(
                children: [
                  Icon(
                    hasFile ? Icons.description : Icons.upload_file,
                    color: ColorManager.gold,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      hasFile ? file!.name : 'Upload your CV (PDF / DOC)',
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        color: hasFile ? Colors.black : Colors.grey,
                      ),
                    ),
                  ),
                  if (hasFile)
                    GestureDetector(
                      onTap: () => onPicked(null),
                      child: const Icon(
                        Icons.close,
                        size: 18,
                        color: Colors.black54,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}