import 'dart:io';

import 'package:flutter/material.dart';
import '../l10n/app_strings.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import '../utils/constants.dart';
import '../utils/theme.dart';

/// A widget for capturing photo/video proof for task completion.
/// Shows a bottom sheet with camera/gallery options, then previews + uploads.
class ProofPicker extends StatefulWidget {
  /// Called with the download URL once media is uploaded.
  final ValueChanged<String> onProofUploaded;

  /// Optional existing proof URL for display.
  final String? existingProofUrl;

  /// Family ID for storage path organization.
  final String familyId;

  /// Task ID for storage path organization.
  final String taskId;

  const ProofPicker({
    super.key,
    required this.onProofUploaded,
    this.existingProofUrl,
    required this.familyId,
    required this.taskId,
  });

  @override
  State<ProofPicker> createState() => _ProofPickerState();
}

class _ProofPickerState extends State<ProofPicker> {
  final ImagePicker _picker = ImagePicker();
  XFile? _selectedFile;
  bool _isUploading = false;
  double _uploadProgress = 0;
  String? _uploadedUrl;
  bool _isVideo = false;

  @override
  void initState() {
    super.initState();
    _uploadedUrl = widget.existingProofUrl;
  }

  @override
  Widget build(BuildContext context) {
    // Already have proof
    if (_uploadedUrl != null && _selectedFile == null) {
      return _buildExistingProof();
    }

    // File selected, showing preview + upload
    if (_selectedFile != null) {
      return _buildPreviewAndUpload();
    }

    // No proof yet, show picker trigger
    return _buildPickerTrigger();
  }

  // ═══════════════════════════════════════════════════════════
  // EXISTING PROOF
  // ═══════════════════════════════════════════════════════════

  Widget _buildExistingProof() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(KibblyTheme.radiusMd),
          child: Image.network(
            _uploadedUrl!,
            height: 200,
            width: double.infinity,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Container(
              height: 200,
              color: KibblyTheme.divider,
              child: const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.broken_image_rounded,
                        color: KibblyTheme.textLight, size: 36),
                    SizedBox(height: 6),
                    Text(
                      'Photo unavailable',
                      style: TextStyle(
                        fontFamily: 'Nunito',
                        fontSize: 13,
                        color: KibblyTheme.textLight,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            const Text(
              '✅ Proof uploaded',
              style: TextStyle(
                fontFamily: 'Nunito',
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: KibblyTheme.accentGreen,
              ),
            ),
            const Spacer(),
            GestureDetector(
              onTap: () => _showPickerSheet(),
              child: const Text(
                'Replace',
                style: TextStyle(
                  fontFamily: 'Nunito',
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: KibblyTheme.primary,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  // ═══════════════════════════════════════════════════════════
  // PICKER TRIGGER
  // ═══════════════════════════════════════════════════════════

  Widget _buildPickerTrigger() {
    return GestureDetector(
      onTap: () => _showPickerSheet(),
      child: Container(
        height: 120,
        decoration: BoxDecoration(
          color: KibblyTheme.primary.withOpacity(0.05),
          borderRadius: BorderRadius.circular(KibblyTheme.radiusMd),
          border: Border.all(
            color: KibblyTheme.primary.withOpacity(0.2),
            width: 2,
            strokeAlign: BorderSide.strokeAlignInside,
          ),
        ),
        child: const Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.camera_alt_rounded,
                size: 36,
                color: KibblyTheme.primary,
              ),
              SizedBox(height: 8),
              Text(
                'Tap to add photo/video proof',
                style: TextStyle(
                  fontFamily: 'Nunito',
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: KibblyTheme.primary,
                ),
              ),
              SizedBox(height: 2),
              Text(
                '📸 Photo · 🎥 Video · 🖼️ Gallery',
                style: TextStyle(
                  fontFamily: 'Nunito',
                  fontSize: 11,
                  color: KibblyTheme.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════
  // PREVIEW + UPLOAD
  // ═══════════════════════════════════════════════════════════

  Widget _buildPreviewAndUpload() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Preview
        ClipRRect(
          borderRadius: BorderRadius.circular(KibblyTheme.radiusMd),
          child: _isVideo
              ? Container(
                  height: 200,
                  width: double.infinity,
                  color: KibblyTheme.primary.withOpacity(0.08),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.videocam_rounded,
                          size: 48,
                          color: KibblyTheme.primary.withOpacity(0.5),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          '🎥 Video selected',
                          style: TextStyle(
                            fontFamily: 'Nunito',
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: KibblyTheme.primary,
                          ),
                        ),
                        Text(
                          _selectedFile!.name,
                          style: const TextStyle(
                            fontFamily: 'Nunito',
                            fontSize: 11,
                            color: KibblyTheme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              : Image.file(
                  File(_selectedFile!.path),
                  height: 200,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
        ),
        const SizedBox(height: 10),

        // Upload progress or buttons
        if (_isUploading)
          Column(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(KibblyTheme.radiusFull),
                child: LinearProgressIndicator(
                  value: _uploadProgress,
                  minHeight: 6,
                  backgroundColor: KibblyTheme.divider,
                  valueColor: const AlwaysStoppedAnimation(
                    KibblyTheme.primary,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Uploading... ${(_uploadProgress * 100).toInt()}%',
                style: const TextStyle(
                  fontFamily: 'Nunito',
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: KibblyTheme.primary,
                ),
              ),
            ],
          )
        else
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => setState(() => _selectedFile = null),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: KibblyTheme.textSecondary,
                    side: const BorderSide(color: KibblyTheme.divider),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(
                        KibblyTheme.radiusFull,
                      ),
                    ),
                  ),
                  child: const Text('Cancel'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _uploadFile,
                  icon: const Icon(Icons.cloud_upload_rounded, size: 18),
                  label: const Text('Upload'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: KibblyTheme.accentGreen,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(
                        KibblyTheme.radiusFull,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
      ],
    );
  }

  // ═══════════════════════════════════════════════════════════
  // BOTTOM SHEET
  // ═══════════════════════════════════════════════════════════

  void _showPickerSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(KibblyTheme.radiusXl),
        ),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Handle
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: KibblyTheme.divider,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                '📸 Add Proof',
                style: TextStyle(
                  fontFamily: 'Nunito',
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: KibblyTheme.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Show that you completed the quest!',
                style: TextStyle(
                  fontFamily: 'Nunito',
                  fontSize: 13,
                  color: KibblyTheme.textSecondary,
                ),
              ),
              const SizedBox(height: 20),

              // Options
              _buildSheetOption(
                icon: Icons.camera_alt_rounded,
                emoji: '📸',
                label: 'Take Photo',
                color: KibblyTheme.primary,
                onTap: () {
                  Navigator.pop(ctx);
                  _pickImage(ImageSource.camera);
                },
              ),
              _buildSheetOption(
                icon: Icons.videocam_rounded,
                emoji: '🎥',
                label: 'Record Video',
                color: KibblyTheme.secondary,
                onTap: () {
                  Navigator.pop(ctx);
                  _pickVideo(ImageSource.camera);
                },
              ),
              _buildSheetOption(
                icon: Icons.photo_library_rounded,
                emoji: '🖼️',
                label: 'Choose from Gallery',
                color: KibblyTheme.accentGreen,
                onTap: () {
                  Navigator.pop(ctx);
                  _pickImage(ImageSource.gallery);
                },
              ),

              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSheetOption({
    required IconData icon,
    required String emoji,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        onTap: onTap,
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(KibblyTheme.radiusMd),
          ),
          child: Center(
            child: Text(emoji, style: const TextStyle(fontSize: 22)),
          ),
        ),
        title: Text(
          label,
          style: const TextStyle(
            fontFamily: 'Nunito',
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: KibblyTheme.textPrimary,
          ),
        ),
        trailing: const Icon(
          Icons.chevron_right_rounded,
          color: KibblyTheme.textLight,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(KibblyTheme.radiusMd),
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════
  // PICK & UPLOAD
  // ═══════════════════════════════════════════════════════════

  Future<void> _pickImage(ImageSource source) async {
    try {
      final file = await _picker.pickImage(
        source: source,
        maxWidth: 1200,
        maxHeight: 1200,
        imageQuality: 80,
      );
      if (file != null) {
        setState(() {
          _selectedFile = file;
          _isVideo = false;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to pick image: $e'),
            backgroundColor: KibblyTheme.error,
          ),
        );
      }
    }
  }

  Future<void> _pickVideo(ImageSource source) async {
    try {
      final file = await _picker.pickVideo(
        source: source,
        maxDuration: const Duration(seconds: 30),
      );
      if (file != null) {
        setState(() {
          _selectedFile = file;
          _isVideo = true;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to pick video: $e'),
            backgroundColor: KibblyTheme.error,
          ),
        );
      }
    }
  }

  Future<void> _uploadFile() async {
    if (_selectedFile == null) return;

    setState(() {
      _isUploading = true;
      _uploadProgress = 0;
    });

    try {
      final ext = _isVideo ? 'mp4' : 'jpg';
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final path =
          '${AppConstants.proofStoragePath}/${widget.familyId}/${widget.taskId}/$timestamp.$ext';

      final ref = FirebaseStorage.instance.ref(path);
      final uploadTask = ref.putFile(File(_selectedFile!.path));

      uploadTask.snapshotEvents.listen((event) {
        if (mounted) {
          setState(() {
            _uploadProgress =
                event.bytesTransferred / event.totalBytes;
          });
        }
      });

      await uploadTask;
      final url = await ref.getDownloadURL();

      setState(() {
        _uploadedUrl = url;
        _selectedFile = null;
        _isUploading = false;
      });

      widget.onProofUploaded(url);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('📸 Proof uploaded!'),
            backgroundColor: KibblyTheme.accentGreen,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(KibblyTheme.radiusMd),
            ),
          ),
        );
      }
    } catch (e) {
      setState(() {
        _isUploading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Upload failed: $e'),
            backgroundColor: KibblyTheme.error,
          ),
        );
      }
    }
  }
}
