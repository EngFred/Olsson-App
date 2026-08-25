import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class IdentityVerificationDialog extends StatefulWidget {
  final Function(String answer) onVerify;
  final VoidCallback onCancel;
  final bool isLoading;

  const IdentityVerificationDialog({
    super.key,
    required this.onVerify,
    required this.onCancel,
    required this.isLoading,
  });

  @override
  State<IdentityVerificationDialog> createState() => _IdentityVerificationDialogState();
}

class _IdentityVerificationDialogState extends State<IdentityVerificationDialog> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = theme.primaryColor;

    return Dialog(
      backgroundColor: theme.scaffoldBackgroundColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(28),
        side: BorderSide(color: primary.withAlpha(50)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Top Bar with Close Button
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const SizedBox(width: 24),
                CircleAvatar(
                  radius: 28,
                  backgroundColor: primary.withAlpha(30),
                  child: Icon(LucideIcons.shieldCheck, color: primary, size: 28),
                ).animate().scale(duration: 300.ms),
                IconButton(
                  icon: const Icon(LucideIcons.x, size: 20),
                  onPressed: widget.isLoading ? null : widget.onCancel,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              'Identity Verification',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w700,
                color: theme.colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Enter your Date of Birth in the format (DD/MM/YYYY) or your girlfriend\'s name to verify it\'s you.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                color: theme.colorScheme.onSurface.withAlpha(160),
                height: 1.4,
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _controller,
              autofocus: true,
              obscureText: true,
              enabled: !widget.isLoading,
              style: TextStyle(color: theme.colorScheme.onSurface),
              decoration: InputDecoration(
                hintText: 'Enter secret answer...',
                prefixIcon: Icon(LucideIcons.key, color: primary, size: 18),
              ),
              onSubmitted: (val) {
                if (val.trim().isNotEmpty && !widget.isLoading) {
                  widget.onVerify(val.trim());
                }
              },
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: primary,
                  foregroundColor: theme.colorScheme.onPrimary,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                ),
                onPressed: widget.isLoading
                    ? null
                    : () {
                        final text = _controller.text.trim();
                        if (text.isNotEmpty) {
                          widget.onVerify(text);
                        }
                      },
                child: widget.isLoading
                    ? SpinKitThreeBounce(color: theme.colorScheme.onPrimary, size: 20)
                    : const Text(
                        'Unlock Olsson AI',
                        style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
