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
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF17212B),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Attach Photo',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 12),
              ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFF2B5278),
                  child: Icon(LucideIcons.camera, color: Color(0xFF3390EC), size: 20),
                ),
                title: const Text('Camera', style: TextStyle(color: Colors.white)),
                onTap: () {
                  Navigator.pop(context);
                  _pickAndCropImage(ImageSource.camera);
                },
              ),
              ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFF2B5278),
                  child: Icon(LucideIcons.image, color: Color(0xFF3390EC), size: 20),
                ),
                title: const Text('Gallery', style: TextStyle(color: Colors.white)),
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
    return Container(
      padding: EdgeInsets.only(
        left: 8,
        right: 8,
        bottom: MediaQuery.of(context).padding.bottom + 6,
        top: 6,
      ),
      decoration: const BoxDecoration(
        color: Color(0xFF17212B), // Telegram dark mode input bar background
        border: Border(
          top: BorderSide(color: Color(0xFF0E1621), width: 1),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // ── Quoted Reply Banner ───────────────────────────────────────────
          if (widget.replyingTo != null)
            Container(
              margin: const EdgeInsets.only(bottom: 6),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFF212D3B),
                borderRadius: BorderRadius.circular(8),
                border: const Border(left: BorderSide(color: Color(0xFF3390EC), width: 3)),
              ),
              child: Row(
                children: [
                  const Icon(LucideIcons.reply, size: 14, color: Color(0xFF3390EC)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.replyingTo!.isUser ? 'Fred' : 'Olsson AI',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF3390EC),
                          ),
                        ),
                        Text(
                          widget.replyingTo!.content,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.white70,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(LucideIcons.x, size: 16, color: Colors.white70),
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
              margin: const EdgeInsets.only(bottom: 6),
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: const Color(0xFF212D3B),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFF3390EC).withAlpha(60)),
              ),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: Image.file(
                      _selectedImageFile!,
                      width: 44,
                      height: 44,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Cropped Image Attached',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          'Ready to send',
                          style: TextStyle(fontSize: 11, color: Colors.white60),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(LucideIcons.x, size: 18, color: Colors.white70),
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

          // ── Telegram Input Bar: [Paperclip/Image] [TextField] [Send/Mic] ──
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              // Telegram Paperclip / Media Attachment Button
              IconButton(
                icon: Icon(
                  LucideIcons.paperclip,
                  color: _selectedImageFile != null ? const Color(0xFF3390EC) : const Color(0xFF767D85),
                  size: 22,
                ),
                onPressed: widget.isLoading ? null : _showImageSourcePicker,
              ),

              // Expanded Text Field
              Expanded(
                child: Container(
                  constraints: const BoxConstraints(maxHeight: 120),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0E1621), // Dark inner telegram pill
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: TextField(
                    controller: _textController,
                    focusNode: _focusNode,
                    minLines: 1,
                    maxLines: 5,
                    style: const TextStyle(color: Colors.white, fontSize: 15),
                    decoration: const InputDecoration(
                      hintText: 'Message',
                      hintStyle: TextStyle(color: Color(0xFF767D85), fontSize: 15),
                      border: InputBorder.none,
                      isDense: true,
                      contentPadding: EdgeInsets.symmetric(vertical: 8),
                    ),
                    onSubmitted: (_) => _handleSend(),
                  ),
                ),
              ),
              const SizedBox(width: 6),

              // Telegram Send Button (Blue circle with paper plane)
              GestureDetector(
                onTap: widget.isLoading ? null : _handleSend,
                child: CircleAvatar(
                  radius: 20,
                  backgroundColor: widget.isLoading
                      ? const Color(0xFF3390EC).withAlpha(120)
                      : const Color(0xFF3390EC),
                  child: const Icon(
                    LucideIcons.send,
                    size: 17,
                    color: Colors.white,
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
