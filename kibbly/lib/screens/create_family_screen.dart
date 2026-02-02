import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../l10n/app_strings.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/providers.dart';
import '../routes/app_router.dart';
import '../utils/theme.dart';

class CreateFamilyScreen extends ConsumerStatefulWidget {
  const CreateFamilyScreen({super.key});

  @override
  ConsumerState<CreateFamilyScreen> createState() => _CreateFamilyScreenState();
}

class _CreateFamilyScreenState extends ConsumerState<CreateFamilyScreen> {
  final _nameController = TextEditingController();
  final _nameFocus = FocusNode();
  File? _selectedPhoto;

  @override
  void dispose() {
    _nameController.dispose();
    _nameFocus.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        final s = AppStrings.of(context);
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: KibblyTheme.textLight,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                ListTile(
                  leading: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: KibblyTheme.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.camera_alt_rounded,
                        color: KibblyTheme.primary),
                  ),
                  title: Text(s.takePhoto,
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                  onTap: () => Navigator.pop(context, ImageSource.camera),
                ),
                ListTile(
                  leading: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: KibblyTheme.accentBlue.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.photo_library_rounded,
                        color: KibblyTheme.accentBlue),
                  ),
                  title: Text(s.chooseFromGallery,
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                  onTap: () => Navigator.pop(context, ImageSource.gallery),
                ),
                if (_selectedPhoto != null)
                  ListTile(
                    leading: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: KibblyTheme.error.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.delete_rounded,
                          color: KibblyTheme.error),
                    ),
                    title: Text(s.removePhoto,
                        style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            color: KibblyTheme.error)),
                    onTap: () {
                      setState(() => _selectedPhoto = null);
                      Navigator.pop(context);
                    },
                  ),
              ],
            ),
          ),
        );
      },
    );

    if (source == null) return;

    final storageService = ref.read(storageServiceProvider);
    final file = await storageService.pickImage(source: source);
    if (file != null) {
      setState(() => _selectedPhoto = file);
    }
  }

  void _createFamily() {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      _showError(AppStrings.of(context).giveFamilyName);
      return;
    }
    if (name.length < 2) {
      _showError(AppStrings.of(context).nameMinChars);
      return;
    }
    ref.read(familySetupProvider.notifier).createFamily(name, photo: _selectedPhoto);
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message,
            style: const TextStyle(fontWeight: FontWeight.w600)),
        backgroundColor: KibblyTheme.error,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(KibblyTheme.radiusMd),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final setupState = ref.watch(familySetupProvider);

    // Navigate when family is created
    ref.listen<FamilySetupState>(familySetupProvider, (prev, next) {
      if (next.isComplete && !(prev?.isComplete ?? false)) {
        context.go(AppRoutes.inviteMembers);
      }
      if (next.error != null && next.error != prev?.error) {
        _showError(next.error!);
      }
    });

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 24),

              // Header
              const Text(
                '🏡',
                style: TextStyle(fontSize: 56),
              ),
              const SizedBox(height: 16),
              Text(
                AppStrings.of(context).createYourFamilySquad,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.displayMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      height: 1.15,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                AppStrings.of(context).createFamilySubtitle,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: KibblyTheme.textSecondary,
                      height: 1.4,
                    ),
              ),

              const SizedBox(height: 40),

              // Family photo — tap to pick
              GestureDetector(
                onTap: _pickPhoto,
                child: Stack(
                  alignment: AlignmentDirectional.bottomEnd,
                  children: [
                    Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(
                        color: KibblyTheme.accentGreen.withOpacity(0.15),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: KibblyTheme.accentGreen.withOpacity(0.3),
                          width: 3,
                          strokeAlign: BorderSide.strokeAlignOutside,
                        ),
                        image: _selectedPhoto != null
                            ? DecorationImage(
                                image: FileImage(_selectedPhoto!),
                                fit: BoxFit.cover,
                              )
                            : null,
                      ),
                      child: _selectedPhoto == null
                          ? const Center(
                              child: Text(
                                '👨‍👩‍👧‍👦',
                                style: TextStyle(fontSize: 48),
                              ),
                            )
                          : null,
                    ),
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: KibblyTheme.primary,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 3),
                      ),
                      child: Icon(
                        _selectedPhoto != null
                            ? Icons.edit_rounded
                            : Icons.camera_alt_rounded,
                        color: Colors.white,
                        size: 16,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 32),

              // Family name input
              TextField(
                controller: _nameController,
                focusNode: _nameFocus,
                textCapitalization: TextCapitalization.words,
                textAlign: TextAlign.center,
                keyboardType: TextInputType.text,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                ),
                decoration: InputDecoration(
                  hintText: AppStrings.of(context).familyNameHint,
                  hintStyle: TextStyle(
                    color: KibblyTheme.textLight,
                    fontWeight: FontWeight.w400,
                    fontSize: 22,
                  ),
                  filled: true,
                  fillColor: const Color(0xFFF0F2F8),
                  border: OutlineInputBorder(
                    borderRadius:
                        BorderRadius.circular(KibblyTheme.radiusLg),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius:
                        BorderRadius.circular(KibblyTheme.radiusLg),
                    borderSide: const BorderSide(
                      color: KibblyTheme.primary,
                      width: 2,
                    ),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 18,
                  ),
                ),
                onSubmitted: (_) => _createFamily(),
              ),

              const SizedBox(height: 32),

              // Create button
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: setupState.isLoading ? null : _createFamily,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: KibblyTheme.accentGreen,
                    shape: RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(KibblyTheme.radiusFull),
                    ),
                  ),
                  child: setupState.isLoading
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: Colors.white,
                          ),
                        )
                      : Text(
                          AppStrings.of(context).createFamily,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                ),
              ),

              const SizedBox(height: 16),

              // Or join existing
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    AppStrings.of(context).alreadyHaveCode,
                    style: TextStyle(
                      color: KibblyTheme.textSecondary,
                      fontSize: 15,
                    ),
                  ),
                  TextButton(
                    onPressed: () => context.go(AppRoutes.joinFamily),
                    child: Text(
                      AppStrings.of(context).joinFamily,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // Fun tips card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: KibblyTheme.accent.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(KibblyTheme.radiusLg),
                  border: Border.all(
                    color: KibblyTheme.accent.withOpacity(0.3),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppStrings.of(context).funTip,
                      style:
                          Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      AppStrings.of(context).funTipContent,
                      style:
                          Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: KibblyTheme.textPrimary,
                                height: 1.4,
                              ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}
