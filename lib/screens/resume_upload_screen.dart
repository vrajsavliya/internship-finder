import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:file_picker/file_picker.dart';
import '../theme/app_colors.dart';
import '../services/resume_parser_service.dart';
import '../services/grok_service.dart';
import '../providers/internship_provider.dart';
import 'main_screen.dart';

class ResumeUploadScreen extends ConsumerStatefulWidget {
  final VoidCallback? onSuccess;
  const ResumeUploadScreen({super.key, this.onSuccess});

  @override
  ConsumerState<ResumeUploadScreen> createState() => _ResumeUploadScreenState();
}

class _ResumeUploadScreenState extends ConsumerState<ResumeUploadScreen> {
  int _currentStep = -1;
  String _statusMessage = '';
  bool _isProcessing = false;
  bool _hasError = false;

  Future<void> _uploadAndProcess() async {
    setState(() {
      _hasError = false;
      _statusMessage = '';
    });

    FilePickerResult? result;
    try {
      result = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'docx', 'txt'],
        withData: true,
      );
    } catch (e) {
      setState(() {
        _hasError = true;
        _statusMessage = 'Could not open file picker: $e';
      });
      return;
    }

    if (result == null || result.files.isEmpty) return;

    setState(() {
      _isProcessing = true;
      _hasError = false;
      _currentStep = 0;
      _statusMessage = 'Loading file...';
    });

    try {
      // --- Step 1: Read bytes ---
      Uint8List? fileBytes;
      if (kIsWeb) {
        fileBytes = result.files.single.bytes;
      } else {
        final path = result.files.single.path;
        if (path != null) {
          fileBytes = await File(path).readAsBytes();
        } else {
          fileBytes = result.files.single.bytes;
        }
      }

      if (fileBytes == null || fileBytes.isEmpty) {
        throw Exception('File is empty or could not be read.');
      }

      // --- Step 2: Extract text ---
      setState(() {
        _currentStep = 1;
        _statusMessage = 'Extracting text from resume...';
      });

      final extension = (result.files.single.extension ?? '').toLowerCase();
      if (extension.isEmpty) {
        throw Exception('Could not determine file type. Please use PDF, DOCX, or TXT.');
      }

      final parser = ref.read(resumeParserProvider);
      final String rawText = await parser.extractText(fileBytes, extension);

      if (rawText.trim().isEmpty) {
        throw Exception('No text could be extracted from the file. Try a different format.');
      }

      // --- Step 3: Grok AI Analysis ---
      setState(() {
        _currentStep = 2;
        _statusMessage = 'AI is analyzing your resume...';
      });

      final grok = ref.read(grokServiceProvider);
      final resumeModel = await grok.analyzeResume(rawText, 'guest_uid');

      ref.read(resumeProvider.notifier).setResume(resumeModel);

      widget.onSuccess?.call();

      // --- Done ---
      setState(() {
        _currentStep = 3;
        _statusMessage = 'Analysis complete! Your profile is ready.';
        _isProcessing = false;
      });

    } catch (e) {
      setState(() {
        _hasError = true;
        _statusMessage = e.toString();
        _isProcessing = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Resume Upload')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Upload area
              GestureDetector(
                onTap: _isProcessing ? null : _uploadAndProcess,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: double.infinity,
                  height: 200,
                  decoration: BoxDecoration(
                    color: AppColors.card,
                    border: Border.all(
                      color: _hasError
                          ? Colors.red
                          : _currentStep == 3
                              ? Colors.green
                              : AppColors.primary,
                      width: 2,
                      style: BorderStyle.solid,
                    ),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        _hasError
                            ? Icons.error_outline
                            : _currentStep == 3
                                ? Icons.check_circle_outline
                                : Icons.cloud_upload_outlined,
                        size: 64,
                        color: _hasError
                            ? Colors.red
                            : _currentStep == 3
                                ? Colors.green
                                : AppColors.primary.withValues(alpha: 0.8),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        _isProcessing
                            ? 'Processing...'
                            : _currentStep == 3
                                ? 'Upload Complete!'
                                : 'Tap to Upload Resume',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              color: _hasError
                                  ? Colors.red
                                  : _currentStep == 3
                                      ? Colors.green
                                      : AppColors.primary,
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Supports PDF, DOCX, TXT',
                        style: TextStyle(color: AppColors.subtext),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 32),

              // Status / Error message — always visible if non-empty
              if (_statusMessage.isNotEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: _hasError
                        ? Colors.red.withValues(alpha: 0.1)
                        : AppColors.card,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: _hasError
                          ? Colors.red.withValues(alpha: 0.3)
                          : AppColors.primary.withValues(alpha: 0.2),
                    ),
                  ),
                  child: Text(
                    _statusMessage,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: _hasError ? Colors.red : AppColors.text,
                        ),
                    textAlign: TextAlign.center,
                  ),
                ),

              if (_isProcessing || _currentStep >= 0) ...[
                const SizedBox(height: 24),
                LinearProgressIndicator(
                  value: _isProcessing ? null : (_currentStep + 1) / 4,
                  backgroundColor: AppColors.card,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    _hasError ? Colors.red : AppColors.primary,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildStep(0, 'Load'),
                    _buildStep(1, 'Extract'),
                    _buildStep(2, 'Analyze'),
                    _buildStep(3, 'Complete'),
                  ],
                ),
              ],

              if (_currentStep == 3) ...[
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.search),
                    label: const Text('View AI Recommendations'),
                    onPressed: () {
                      // Navigate to discovery tab (index 1) via Riverpod
                      ref.read(mainTabIndexProvider.notifier).setTab(1);
                    },
                  ),
                ),
              ],

              if (_hasError) ...[
                const SizedBox(height: 16),
                TextButton.icon(
                  icon: const Icon(Icons.refresh),
                  label: const Text('Try Again'),
                  onPressed: () {
                    setState(() {
                      _hasError = false;
                      _statusMessage = '';
                      _currentStep = -1;
                    });
                    _uploadAndProcess();
                  },
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStep(int step, String label) {
    final bool isActive = _currentStep >= step;
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: isActive
                ? (_hasError && step == _currentStep ? Colors.red : AppColors.primary)
                : AppColors.card,
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.check,
            size: 16,
            color: isActive ? Colors.white : AppColors.subtext,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: TextStyle(
            color: isActive ? AppColors.text : AppColors.subtext,
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}
