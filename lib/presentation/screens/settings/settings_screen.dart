import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/theme/app_theme.dart';
import '../../bloc/theme/theme_bloc.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = theme.primaryColor;

    final themeOptions = [
      (
        mode: AppThemeMode.cyberpunk,
        name: 'Cyberpunk Neon',
        desc: 'Dark Electric Purple & Neon Cyan',
        color: const Color(0xFF00F0FF),
      ),
      (
        mode: AppThemeMode.midnightEmerald,
        name: 'Midnight Emerald',
        desc: 'Sophisticated Dark Forest & Electric Green',
        color: const Color(0xFF10B981),
      ),
      (
        mode: AppThemeMode.deepOcean,
        name: 'Deep Ocean',
        desc: 'Aquatic Indigo & Sapphire Blue',
        color: const Color(0xFF38BDF8),
      ),
      (
        mode: AppThemeMode.royalAmethyst,
        name: 'Royal Amethyst',
        desc: 'Luxury Deep Violet & Lilac',
        color: const Color(0xFFA855F7),
      ),
      (
        mode: AppThemeMode.obsidianOnyx,
        name: 'Obsidian Onyx',
        desc: 'Monochrome OLED Black & Platinum Minimalist',
        color: const Color(0xFFE2E8F0),
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Theme & Settings'),
      ),
      body: BlocBuilder<ThemeBloc, ThemeState>(
        builder: (context, state) {
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text(
                'Personalized Themes',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: primary,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Select from 5 luxury dark aesthetic themes built for Olsson.',
                style: TextStyle(
                  fontSize: 13,
                  color: theme.colorScheme.onSurface.withAlpha(140),
                ),
              ),
              const SizedBox(height: 20),
              ...themeOptions.map((opt) {
                final isSelected = opt.mode == state.themeMode;
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Material(
                    color: isSelected ? primary.withAlpha(20) : theme.cardColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: BorderSide(
                        color: isSelected ? primary : primary.withAlpha(25),
                        width: isSelected ? 1.8 : 1,
                      ),
                    ),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () {
                        context.read<ThemeBloc>().add(ChangeThemeEvent(opt.mode));
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 16,
                              backgroundColor: opt.color,
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    opt.name,
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 15,
                                      color: isSelected ? primary : theme.colorScheme.onSurface,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    opt.desc,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: theme.colorScheme.onSurface.withAlpha(140),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (isSelected)
                              Icon(LucideIcons.checkCircle2, color: primary, size: 22),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ],
          );
        },
      ),
    );
  }
}
