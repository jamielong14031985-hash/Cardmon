import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';

class SmartScanScreen extends StatefulWidget {
  const SmartScanScreen({super.key});

  @override
  State<SmartScanScreen> createState() => _SmartScanScreenState();
}

class _SmartScanScreenState extends State<SmartScanScreen> {
  final ImagePicker _imagePicker = ImagePicker();
  final TextRecognizer _textRecognizer =
      TextRecognizer(script: TextRecognitionScript.latin);

  File? _selectedImage;
  bool _isProcessing = false;
  String _recognizedText = '';
  List<String> _emails = <String>[];
  List<String> _phones = <String>[];
  List<String> _urls = <String>[];

  @override
  void dispose() {
    _textRecognizer.close();
    super.dispose();
  }

  Future<void> _pickFromCamera() async {
    await _pickImage(ImageSource.camera);
  }

  Future<void> _pickFromGallery() async {
    await _pickImage(ImageSource.gallery);
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? pickedFile = await _imagePicker.pickImage(
        source: source,
        imageQuality: 92,
      );

      if (pickedFile == null) return;

      final File imageFile = File(pickedFile.path);

      if (!mounted) return;
      setState(() {
        _selectedImage = imageFile;
        _recognizedText = '';
        _emails = <String>[];
        _phones = <String>[];
        _urls = <String>[];
      });

      await _scanImage(imageFile);
    } catch (e) {
      _showSnackBar('Failed to pick image: $e');
    }
  }

  Future<void> _scanImage(File imageFile) async {
    try {
      if (!mounted) return;
      setState(() {
        _isProcessing = true;
      });

      final InputImage inputImage = InputImage.fromFile(imageFile);
      final RecognizedText recognizedText =
          await _textRecognizer.processImage(inputImage);

      final String text = recognizedText.text.trim();

      if (!mounted) return;
      setState(() {
        _recognizedText = text;
        _emails = _extractEmails(text);
        _phones = _extractPhones(text);
        _urls = _extractUrls(text);
        _isProcessing = false;
      });

      if (text.isEmpty) {
        _showSnackBar('No text found in the selected image.');
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isProcessing = false;
      });
      _showSnackBar('Failed to scan image: $e');
    }
  }

  List<String> _extractEmails(String text) {
    final RegExp emailRegex = RegExp(
      r'\b[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}\b',
    );

    return emailRegex
        .allMatches(text)
        .map((RegExpMatch match) => match.group(0)!)
        .toSet()
        .toList();
  }

  List<String> _extractPhones(String text) {
    final RegExp phoneRegex = RegExp(
      r'(?:(?:\+?\d{1,3}[\s\-]?)?(?:\(?\d{2,4}\)?[\s\-]?)?\d{3,4}[\s\-]?\d{3,4}(?:[\s\-]?\d{2,4})?)',
    );

    final Set<String> phones = <String>{};

    for (final RegExpMatch match in phoneRegex.allMatches(text)) {
      final String value = (match.group(0) ?? '').trim();
      final String digitsOnly = value.replaceAll(RegExp(r'\D'), '');

      if (digitsOnly.length >= 7) {
        phones.add(value);
      }
    }

    return phones.toList();
  }

  List<String> _extractUrls(String text) {
    final RegExp urlRegex = RegExp(
      r'\b((https?:\/\/)?(www\.)?[A-Za-z0-9\-]+\.[A-Za-z]{2,}([\/\w\-.?=&%+]*)?)',
      caseSensitive: false,
    );

    return urlRegex
        .allMatches(text)
        .map((RegExpMatch match) => match.group(0)!)
        .toSet()
        .toList();
  }

  Future<void> _copyRecognizedText() async {
    if (_recognizedText.trim().isEmpty) {
      _showSnackBar('Nothing to copy yet.');
      return;
    }

    await Clipboard.setData(ClipboardData(text: _recognizedText));
    _showSnackBar('Scanned text copied to clipboard.');
  }

  void _clearAll() {
    setState(() {
      _selectedImage = null;
      _recognizedText = '';
      _emails = <String>[];
      _phones = <String>[];
      _urls = <String>[];
      _isProcessing = false;
    });
  }

  void _showSnackBar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Widget _buildActionButtons() {
    return Row(
      children: <Widget>[
        Expanded(
          child: FilledButton.icon(
            onPressed: _isProcessing ? null : _pickFromCamera,
            icon: const Icon(Icons.camera_alt_rounded),
            label: const Text('Camera'),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: FilledButton.icon(
            onPressed: _isProcessing ? null : _pickFromGallery,
            icon: const Icon(Icons.photo_library_rounded),
            label: const Text('Gallery'),
          ),
        ),
      ],
    );
  }

  Widget _buildImagePreview() {
    return AspectRatio(
      aspectRatio: 4 / 3,
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: Theme.of(context).colorScheme.outlineVariant,
          ),
        ),
        child: _selectedImage == null
            ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Icon(
                    Icons.document_scanner_outlined,
                    size: 52,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Pick an image to scan',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 6),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Text(
                      'Capture a document, receipt, note, or any text-heavy image.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                ],
              )
            : ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Image.file(
                  _selectedImage!,
                  fit: BoxFit.cover,
                ),
              ),
      ),
    );
  }

  Widget _buildSummaryCard() {
    final int wordCount = _recognizedText.trim().isEmpty
        ? 0
        : _recognizedText
            .trim()
            .split(RegExp(r'\s+'))
            .where((String word) => word.isNotEmpty)
            .length;

    return Card(
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: <Widget>[
            Expanded(
              child: _MetricTile(
                label: 'Words',
                value: '$wordCount',
                icon: Icons.text_fields_rounded,
              ),
            ),
            Expanded(
              child: _MetricTile(
                label: 'Emails',
                value: '${_emails.length}',
                icon: Icons.email_outlined,
              ),
            ),
            Expanded(
              child: _MetricTile(
                label: 'Phones',
                value: '${_phones.length}',
                icon: Icons.phone_outlined,
              ),
            ),
            Expanded(
              child: _MetricTile(
                label: 'Links',
                value: '${_urls.length}',
                icon: Icons.link_rounded,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChipsSection({
    required String title,
    required List<String> values,
    required IconData icon,
  }) {
    if (values.isEmpty) return const SizedBox.shrink();

    return Card(
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Icon(icon, size: 20),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: values
                  .map(
                    (String value) => ActionChip(
                      label: Text(value),
                      onPressed: () async {
                        await Clipboard.setData(ClipboardData(text: value));
                        _showSnackBar('$title item copied.');
                      },
                    ),
                  )
                  .toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecognizedTextCard() {
    return Card(
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Text(
                  'Recognized Text',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const Spacer(),
                IconButton(
                  tooltip: 'Copy text',
                  onPressed: _copyRecognizedText,
                  icon: const Icon(Icons.copy_rounded),
                ),
                IconButton(
                  tooltip: 'Clear',
                  onPressed: _clearAll,
                  icon: const Icon(Icons.delete_outline_rounded),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              constraints: const BoxConstraints(minHeight: 180),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(16),
              ),
              child: SelectableText(
                _recognizedText.isEmpty
                    ? 'Scanned text will appear here.'
                    : _recognizedText,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      height: 1.45,
                    ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingOverlay() {
    if (!_isProcessing) return const SizedBox.shrink();

    return Container(
      color: Colors.black.withValues(alpha: 0.25),
      child: const Center(
        child: Card(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                CircularProgressIndicator(),
                SizedBox(height: 16),
                Text('Scanning image...'),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Smart Scan'),
        centerTitle: true,
      ),
      body: Stack(
        children: <Widget>[
          SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: <Widget>[
                _buildImagePreview(),
                const SizedBox(height: 16),
                _buildActionButtons(),
                const SizedBox(height: 16),
                if (_recognizedText.isNotEmpty) ...<Widget>[
                  _buildSummaryCard(),
                  const SizedBox(height: 12),
                  _buildChipsSection(
                    title: 'Emails',
                    values: _emails,
                    icon: Icons.email_outlined,
                  ),
                  if (_emails.isNotEmpty) const SizedBox(height: 12),
                  _buildChipsSection(
                    title: 'Phone Numbers',
                    values: _phones,
                    icon: Icons.phone_outlined,
                  ),
                  if (_phones.isNotEmpty) const SizedBox(height: 12),
                  _buildChipsSection(
                    title: 'Links',
                    values: _urls,
                    icon: Icons.link_rounded,
                  ),
                  if (_urls.isNotEmpty) const SizedBox(height: 12),
                ],
                _buildRecognizedTextCard(),
              ],
            ),
          ),
          _buildLoadingOverlay(),
        ],
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        Icon(icon, size: 22),
        const SizedBox(height: 8),
        Text(
          value,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}
