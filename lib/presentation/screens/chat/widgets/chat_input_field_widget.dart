import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:olsson_app/domain/entities/chat_entities.dart';

class ChatInputFieldWidget extends StatefulWidget {
  final Function(String message, String? imageData) onSend;
  final ChatMessage? replyingTo;
  final VoidCallback onCancelReply;
  final bool isLoading;

  const ChatInputFieldWidget({
    super.key,
    required this.onSend,
    this.replyingTo,
    required this.onCancelReply,
    required this.isLoading,
  });

  @override
  State<ChatInputFieldWidget> createState() => _ChatInputFieldWidgetState();
}

class _ChatInputFieldWidgetState extends State<ChatInputFieldWidget> {
  final TextEditingController _textController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  final ImagePicker _picker = ImagePicker();

  String? _selectedImageBase64;
  File? _selectedImageFile;

  Future<void> _pickAndCropImage(ImageSource source) async {
    try {
      final primaryColor = Theme.of(context).primaryColor;
      final XFile? pickedFile = await _picker.pickImage(
        source: source,
        maxWidth: 1920,
        maxHeight: 1920,
        imageQuality: 85,
      );

      if (pickedFile == null || !mounted) return;

      final CroppedFile? croppedFile = await ImageCropper().cropImage(
        sourcePath: pickedFile.path,
        uiSettings: [
          AndroidUiSettings(
            toolbarTitle: 'Edit & Crop',
            toolbarColor: const Color(0xFF0F172A),
            statusBarLight: false,
            toolbarWidgetColor: Colors.white,
            backgroundColor: const Color(0xFF0A0E1A),
            activeControlsWidgetColor: primaryColor,
            dimmedLayerColor: const Color(0xCC000000),
            cropFrameColor: primaryColor,
            cropGridColor: primaryColor.withAlpha(120),
            initAspectRatio: CropAspectRatioPreset.original,
            lockAspectRatio: false,
            aspectRatioPresets: [
              CropAspectRatioPreset.original,
              CropAspectRatioPreset.square,
              CropAspectRatioPreset.ratio4x3,
              CropAspectRatioPreset.ratio16x9,
            ],
          ),
        ],
      );

      if (croppedFile != null) {
        final bytes = await File(croppedFile.path).readAsBytes();
        setState(() {
          _selectedImageFile = File(croppedFile.path);
          _selectedImageBase64 = base64Encode(bytes);
        });
      }
    } catch (e) {
      debugPrint('Error picking/cropping image: $e');
    }
  }

  void _showImageSourcePicker() {
    final theme = Theme.of(context);
    final primary = theme.primaryColor;

    showModalBottomSheet(
      context: context,
      backgroundColor: theme.scaffoldBackgroundColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: theme.colorScheme.onSurface.withAlpha(40),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Attach Image',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: theme.colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 16),
              ListTile(
                leading: CircleAvatar(
                  backgroundColor: primary.withAlpha(25),
                  child: Icon(LucideIcons.camera, color: primary, size: 20),
                ),
                title: const Text('Take a photo (Camera)'),
                onTap: () {
                  Navigator.pop(context);
                  _pickAndCropImage(ImageSource.camera);
                },
              ),
              ListTile(
                leading: CircleAvatar(
                  backgroundColor: primary.withAlpha(25),
                  child: Icon(LucideIcons.image, color: primary, size: 20),
                ),
                title: const Text('Choose from Gallery'),
                onTap: () {
                  Navigator.pop(context);
                  _pickAndCropImage(ImageSource.gallery);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _handleSend() {
    final text = _textController.text.trim();
    if ((text.isEmpty && _selectedImageBase64 == null) || widget.isLoading) return;
    _focusNode.unfocus();
    widget.onSend(text.isEmpty ? 'Here is an image' : text, _selectedImageBase64);
    _textController.clear();
    setState(() {
      _selectedImageBase64 = null;
      _selectedImageFile = null;
    });
  }

  @override
  void dispose() {
    _textController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = theme.primaryColor;

    return Container(
      padding: EdgeInsets.only(
        left: 14,
        right: 14,
        bottom: MediaQuery.of(context).padding.bottom + 8,
        top: 8,
      ),
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        border: Border(
          top: BorderSide(color: primary.withAlpha(25), width: 1),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // ── Quoted Reply Banner ───────────────────────────────────────────
          if (widget.replyingTo != null)
            Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border(left: BorderSide(color: primary, width: 3)),
              ),
              child: Row(
                children: [
                  Icon(LucideIcons.reply, size: 14, color: primary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.replyingTo!.isUser ? 'Replying to yourself' : 'Replying to Olsson',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: primary,
                          ),
                        ),
                        Text(
                          widget.replyingTo!.content,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            color: theme.colorScheme.onSurface.withAlpha(150),
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(LucideIcons.x, size: 16),
                    onPressed: widget.onCancelReply,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
            ),

          // ── Attached Image Preview Banner ────────────────────────────────
          if (_selectedImageFile != null)
            Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: primary.withAlpha(40)),
              ),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.file(
                      _selectedImageFile!,
                      width: 50,
                      height: 50,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Cropped Image Attached',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                            color: theme.colorScheme.onSurface,
                          ),
                        ),
                        Text(
                          'Ready to send with prompt',
                          style: TextStyle(
                            fontSize: 11,
                            color: theme.colorScheme.onSurface.withAlpha(130),
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(LucideIcons.x, size: 18),
                    onPressed: () {
                      setState(() {
                        _selectedImageBase64 = null;
                        _selectedImageFile = null;
                      });
                    },
                  ),
                ],
              ),
            ),

          // ── Text Input, Attach, & Send Button ─────────────────────────────
          Row(
            children: [
              // Image Picker Button
              IconButton(
                icon: Icon(
                  LucideIcons.imagePlus,
                  color: _selectedImageFile != null ? primary : theme.colorScheme.onSurface.withAlpha(160),
                  size: 22,
                ),
                onPressed: widget.isLoading ? null : _showImageSourcePicker,
              ),
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surface,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: primary.withAlpha(30)),
                  ),
                  child: TextField(
                    controller: _textController,
                    focusNode: _focusNode,
                    minLines: 1,
                    maxLines: 5,
                    style: TextStyle(color: theme.colorScheme.onSurface, fontSize: 15),
                    decoration: InputDecoration(
                      hintText: 'Message Olsson...',
                      hintStyle: TextStyle(color: theme.colorScheme.onSurface.withAlpha(100)),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                    ),
                    onSubmitted: (_) => _handleSend(),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: widget.isLoading ? null : _handleSend,
                child: CircleAvatar(
                  radius: 22,
                  backgroundColor: widget.isLoading ? primary.withAlpha(80) : primary,
                  child: Icon(
                    LucideIcons.send,
                    size: 18,
                    color: theme.colorScheme.onPrimary,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
