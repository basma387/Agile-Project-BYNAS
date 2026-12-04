import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../theme/colors.dart';
import 'colors.dart';

/// Reusable field widget: label + text field
/// استخدمه لأي حقل: Name, Job title, Country, Password, DOB, ...
class LabeledField extends StatelessWidget {
  final String label;
  final String hint;
  final TextEditingController? controller;
  final bool obscure;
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
    this.maxLines = 1,
    this.keyboardType = TextInputType.text,
    this.onTap,
    this.readOnly = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 10, bottom: 4),
            child: Text(
              label,
              style: const TextStyle(
                fontFamily: 'monospace',
                fontWeight: FontWeight.bold,
                fontSize: 13,
                color: Colors.black,
              ),
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(6),
              boxShadow: const [
                BoxShadow(
                    color: Colors.black26, offset: Offset(0, 2), blurRadius: 3),
              ],
            ),
            child: TextField(
              controller: controller,
              obscureText: obscure,
              maxLines: maxLines,
              keyboardType: keyboardType,
              readOnly: readOnly,
              onTap: onTap,
              style: const TextStyle(fontSize: 13),
              decoration: InputDecoration(
                hintText: hint,
                hintStyle: const TextStyle(fontSize: 12, color: Colors.grey),
                isDense: true,
                border: InputBorder.none,
                contentPadding:
                const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              ),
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
            padding: EdgeInsets.only(left: 10, bottom: 4),
            child: Text(
              'CV (optional)',
              style: TextStyle(
                fontFamily: 'monospace',
                fontWeight: FontWeight.bold,
                fontSize: 13,
                color: Colors.black,
              ),
            ),
          ),
          InkWell(
            onTap: _pick,
            borderRadius: BorderRadius.circular(6),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(6),
                boxShadow: const [
                  BoxShadow(
                      color: Colors.black26,
                      offset: Offset(0, 2),
                      blurRadius: 3),
                ],
              ),
              child: Row(
                children: [
                  Icon(hasFile ? Icons.description : Icons.upload_file,
                      color: ColorManager.gold, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      hasFile ? file!.name : 'Upload your CV (PDF / DOC)',
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        color: hasFile ? Colors.black : Colors.grey,
                      ),
                    ),
                  ),
                  if (hasFile)
                    GestureDetector(
                      onTap: () => onPicked(null),
                      child: const Icon(Icons.close,
                          size: 18, color: Colors.black54),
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