import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/enums/app_enums.dart';
import '../../../../core/localization/localization_provider.dart';
import '../../../../l10n/app_localizations.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  String _themeMode = 'system';

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _themeMode = prefs.getString(AppConstants.themeKey) ?? 'system';
    });
  }

  Future<void> _saveSetting(String key, String value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(key, value);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final locale = ref.watch(localizationProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.settings),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ===== قسم التفضيلات =====
          _buildSectionHeader(context, 'التفضيلات', Icons.settings),
          
          // اللغة
          _buildSettingsCard(
            context,
            title: l10n.language,
            icon: Icons.language,
            color: AppColors.primary,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: DropdownButton<String>(
                value: locale.languageCode,
                items: [
                  const DropdownMenuItem(
                    value: 'en',
                    child: Row(
                      children: [
                        Icon(Icons.g_translate, size: 16),
                        SizedBox(width: 4),
                        Text('English', style: TextStyle(fontSize: 14)),
                      ],
                    ),
                  ),
                  const DropdownMenuItem(
                    value: 'ar',
                    child: Row(
                      children: [
                        Icon(Icons.g_translate, size: 16),
                        SizedBox(width: 4),
                        Text('عربي', style: TextStyle(fontSize: 14)),
                      ],
                    ),
                  ),
                ],
                onChanged: (value) {
                  if (value == 'en') {
                    ref.read(localizationProvider.notifier)
                        .changeLanguage(Language.english);
                  } else if (value == 'ar') {
                    ref.read(localizationProvider.notifier)
                        .changeLanguage(Language.arabic);
                  }
                },
                underline: const SizedBox(),
                icon: const Icon(Icons.arrow_drop_down, color: AppColors.primary),
                dropdownColor: isDark ? Colors.grey.shade800 : Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 8),
          
          // المظهر - ✅ الحل الصحيح
          _buildSettingsCard(
            context,
            title: l10n.theme,
            icon: Icons.palette,
            color: AppColors.info,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              decoration: BoxDecoration(
                color: AppColors.info.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: DropdownButton<String>(
                value: _themeMode,
                items: [
                  const DropdownMenuItem(
                    value: 'light',
                    child: Row(
                      children: [
                        Icon(Icons.light_mode, size: 16),
                        SizedBox(width: 4),
                        Text('فاتح', style: TextStyle(fontSize: 14)),
                      ],
                    ),
                  ),
                  const DropdownMenuItem(
                    value: 'dark',
                    child: Row(
                      children: [
                        Icon(Icons.dark_mode, size: 16),
                        SizedBox(width: 4),
                        Text('داكن', style: TextStyle(fontSize: 14)),
                      ],
                    ),
                  ),
                  const DropdownMenuItem(
                    value: 'system',
                    child: Row(
                      children: [
                        Icon(Icons.settings_suggest, size: 16),
                        SizedBox(width: 4),
                        Text('النظام', style: TextStyle(fontSize: 14)),
                      ],
                    ),
                  ),
                ],
                onChanged: (value) async {
                  if (value != null) {
                    await _saveSetting(AppConstants.themeKey, value);
                    // ✅ استخدام GoRouter لإعادة التوجيه
                    if (context.mounted) {
                      context.go('/settings');
                    }
                  }
                },
                underline: const SizedBox(),
                icon: const Icon(Icons.arrow_drop_down, color: AppColors.info),
                dropdownColor: isDark ? Colors.grey.shade800 : Colors.white,
              ),
            ),
          ),
          
          const SizedBox(height: 24),
          
          // ===== قسم معلومات التطبيق =====
          _buildSectionHeader(context, 'معلومات التطبيق', Icons.info),
          
          // عن التطبيق
          _buildSettingsCard(
            context,
            title: l10n.about,
            icon: Icons.info,
            color: AppColors.primary,
            onTap: () {
              showAboutDialog(
                context: context,
                applicationName: AppConstants.appName,
                applicationVersion: '1.0.0',
                applicationIcon: const Icon(Icons.fitness_center, size: 40),
                children: [
                  const SizedBox(height: 8),
                  const Text(
                    'تطبيق متكامل لتتبع التمارين والتغذية',
                    style: TextStyle(fontSize: 14),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'تم التطوير باستخدام Flutter',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              );
            },
          ),
          
          const SizedBox(height: 24),
          
          // ===== قسم المطور =====
          _buildSectionHeader(context, 'المطور', Icons.code),
          
          // اسم المطور
          _buildSettingsCard(
            context,
            title: 'المطور',
            icon: Icons.person,
            color: Colors.purple,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.purple.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.purple.withOpacity(0.2)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.star, color: Colors.amber, size: 14),
                  const SizedBox(width: 4),
                  Text(
                    'Hussein Essam',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: Colors.purple.shade700,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          
          // الإصدار
          _buildSettingsCard(
            context,
            title: 'الإصدار',
            icon: Icons.code,
            color: Colors.grey.shade600,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.grey.shade200,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text(
                '1.0.0',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: _buildBottomNavigationBar(context),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, color: AppColors.grey500, size: 20),
          const SizedBox(width: 8),
          Text(
            title,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: AppColors.grey500,
              letterSpacing: 0.5,
            ),
          ),
          const Expanded(
            child: Divider(),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsCard(
    BuildContext context, {
    required String title,
    required IconData icon,
    Widget? child,
    VoidCallback? onTap,
    Color? color,
  }) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: (color ?? AppColors.primary).withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            icon,
            color: color ?? AppColors.primary,
            size: 22,
          ),
        ),
        title: Text(
          title,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w500,
            color: color,
          ),
        ),
        trailing: child ?? const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
        onTap: onTap,
      ),
    );
  }

  Widget _buildBottomNavigationBar(BuildContext context) {
    return BottomNavigationBar(
      currentIndex: 4,
      selectedItemColor: AppColors.primary,
      unselectedItemColor: Colors.grey.shade500,
      items: const [
        BottomNavigationBarItem(
          icon: Icon(Icons.home),
          label: 'الرئيسية',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.fitness_center),
          label: 'التمارين',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.calculate),
          label: 'السعرات',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.history),
          label: 'التاريخ',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.settings),
          label: 'الإعدادات',
        ),
      ],
      onTap: (index) {
        switch (index) {
          case 0:
            context.go('/');
            break;
          case 1:
            context.go('/workout');
            break;
          case 2:
            context.go('/calories');
            break;
          case 3:
            context.go('/history');
            break;
          case 4:
            context.go('/settings');
            break;
        }
      },
    );
  }
}