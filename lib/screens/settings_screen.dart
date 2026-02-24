import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../providers/radio_provider.dart';
import '../constants/app_colors.dart';
import '../constants/app_constants.dart';

/// Pantalla de configuración
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final radioProvider = Provider.of<RadioProvider>(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: isDark ? AppColors.gradientDark : AppColors.gradientLight,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  children: [
                    Text('Configuración',
                        style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: isDark
                                ? AppColors.textPrimaryDark
                                : AppColors.textPrimaryLight)),
                  ],
                ),
              ),

              Expanded(
                child: ListView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    // Apariencia
                    _buildSectionTitle('Apariencia', isDark),
                    _buildSettingCard(
                      context,
                      isDark,
                      icon: Icons.brightness_6,
                      title: 'Tema',
                      subtitle: _getThemeLabel(radioProvider.themeMode),
                      onTap: () => _showThemeDialog(context, radioProvider),
                    ),
                    const SizedBox(height: 12),

                    // // Idioma
                    // _buildSectionTitle('Idioma', isDark),
                    // _buildSettingCard(
                    //   context,
                    //   isDark,
                    //   icon: Icons.language,
                    //   title: 'Idioma',
                    //   subtitle: radioProvider.language == 'es'
                    //       ? 'Español'
                    //       : 'English',
                    //   onTap: () => _showLanguageDialog(context, radioProvider),
                    // ),
                    // const SizedBox(height: 12),

                    // Notificaciones
                    // _buildSectionTitle('Notificaciones', isDark),
                    // _buildSettingCard(
                    //   context,
                    //   isDark,
                    //   icon: Icons.notifications,
                    //   title: 'Notificaciones',
                    //   subtitle: radioProvider.notificationsEnabled
                    //       ? 'Activadas'
                    //       : 'Desactivadas',
                    //   trailing: Switch(
                    //     value: radioProvider.notificationsEnabled,
                    //     activeColor: AppColors.highlightDark,
                    //     onChanged: (value) =>
                    //         radioProvider.setNotificationsEnabled(value),
                    //   ),
                    // ),
                    // const SizedBox(height: 12),

                    // Acerca de
                    _buildSectionTitle('Acerca de', isDark),
                    _buildSettingCard(context, isDark,
                        icon: Icons.info_outline,
                        title: 'Versión',
                        subtitle: AppConstants.appVersion),
                    const SizedBox(height: 12),

                    // Información de contacto
                    if (radioProvider.config != null) ...[
                      _buildSectionTitle('Contacto', isDark),
                      if (radioProvider.config!.contact.website != null)
                        _buildSettingCard(context, isDark,
                            icon: Icons.web,
                            title: 'Sitio Web',
                            subtitle: radioProvider.config!.contact.website!
                                .replaceAll('https://', '')
                                .replaceAll('http://', ''),
                            onTap: () => _launchURL(
                                radioProvider.config!.contact.website!)),
                      const SizedBox(height: 12),
                      if (radioProvider.config!.contact.email != null)
                        _buildSettingCard(context, isDark,
                            icon: Icons.email,
                            title: 'Email',
                            subtitle: radioProvider.config!.contact.email!,
                            onTap: () => _launchURL(
                                'mailto:${radioProvider.config!.contact.email!}')),
                      const SizedBox(height: 12),
                      if (radioProvider.config!.contact.phone != null)
                        _buildSettingCard(context, isDark,
                            icon: Icons.phone,
                            title: 'Teléfono',
                            subtitle: radioProvider.config!.contact.phone!,
                            onTap: () => _launchURL(
                                'tel:${radioProvider.config!.contact.phone!}')),
                      const SizedBox(height: 12),
                      if (radioProvider.config!.contact.address != null)
                        _buildSettingCard(context, isDark,
                            icon: Icons.location_on,
                            title: 'Dirección',
                            subtitle: radioProvider.config!.contact.address!),
                      const SizedBox(height: 12),
                    ],

                    // Redes sociales
                    _buildSectionTitle('Redes Sociales', isDark),
                    if (radioProvider.config != null)
                      Wrap(
                        alignment: WrapAlignment.spaceEvenly,
                        spacing: 12,
                        runSpacing: 12,
                        children: [
                          if (radioProvider.config!.socialMedia.facebook != null)
                            _buildSocialButton(
                                context,
                                Icons.facebook,
                                () => _launchURL(
                                    radioProvider.config!.socialMedia.facebook!)),
                          if (radioProvider.config!.contact.whatsapp != null)
                            _buildSocialButton(
                                context,
                                Icons.phone,
                                () => _launchURL(
                                    'https://wa.me/${radioProvider.config!.contact.whatsapp!.replaceAll('+', '').replaceAll(' ', '')}')),
                          if (radioProvider.config!.socialMedia.instagram != null)
                            _buildSocialButton(
                                context,
                                Icons.camera_alt,
                                () => _launchURL(
                                    radioProvider.config!.socialMedia.instagram!)),
                          if (radioProvider.config!.socialMedia.twitter != null)
                            _buildSocialButton(
                                context,
                                Icons.alternate_email,
                                () => _launchURL(
                                    radioProvider.config!.socialMedia.twitter!)),
                          if (radioProvider.config!.socialMedia.youtube != null)
                            _buildSocialButton(
                                context,
                                Icons.play_circle_outline,
                                () => _launchURL(
                                    radioProvider.config!.socialMedia.youtube!)),
                          if (radioProvider.config!.socialMedia.tiktok != null)
                            _buildSocialButton(
                                context,
                                Icons.music_note,
                                () => _launchURL(
                                    radioProvider.config!.socialMedia.tiktok!)),
                        ],
                      )
                    else
                      // Fallback a las constantes si no hay configuración
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          _buildSocialButton(context, Icons.facebook,
                              () => _launchURL(AppConstants.facebookUrl)),
                          _buildSocialButton(context, Icons.phone,
                              () => _launchURL(AppConstants.whatsappNumber)),
                          _buildSocialButton(context, Icons.camera_alt,
                              () => _launchURL(AppConstants.instagramUrl)),
                          _buildSocialButton(context, Icons.alternate_email,
                              () => _launchURL(AppConstants.twitterUrl)),
                        ],
                      ),
                    const SizedBox(height: 40),

                    // Footer - Firma
                    _buildFooter(context, isDark),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title, bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Text(title,
          style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.highlightDark)),
    );
  }

  Widget _buildSettingCard(BuildContext context, bool isDark,
      {required IconData icon,
      required String title,
      String? subtitle,
      VoidCallback? onTap,
      Widget? trailing}) {
    return Container(
      decoration: BoxDecoration(
          color: isDark
              ? Colors.white.withOpacity(0.05)
              : Colors.black.withOpacity(0.03),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
              color: isDark
                  ? Colors.white.withOpacity(0.1)
                  : Colors.black.withOpacity(0.05))),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(15),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(icon, color: AppColors.highlightDark, size: 28),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title,
                          style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                              color: isDark
                                  ? AppColors.textPrimaryDark
                                  : AppColors.textPrimaryLight)),
                      if (subtitle != null) ...[
                        const SizedBox(height: 4),
                        Text(subtitle,
                            style: TextStyle(
                                fontSize: 14,
                                color: isDark
                                    ? AppColors.textSecondaryDark
                                    : AppColors.textSecondaryLight)),
                      ],
                    ],
                  ),
                ),
                trailing ??
                    (onTap != null
                        ? Icon(Icons.chevron_right,
                            color: isDark
                                ? AppColors.textSecondaryDark
                                : AppColors.textSecondaryLight)
                        : const SizedBox.shrink()),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSocialButton(
      BuildContext context, IconData icon, VoidCallback onTap) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      decoration: BoxDecoration(
          color: isDark
              ? Colors.white.withOpacity(0.05)
              : Colors.black.withOpacity(0.03),
          shape: BoxShape.circle,
          border: Border.all(
              color: isDark
                  ? Colors.white.withOpacity(0.1)
                  : Colors.black.withOpacity(0.05))),
      child: IconButton(
          icon: Icon(icon, color: AppColors.highlightDark, size: 28),
          onPressed: onTap),
    );
  }

  Widget _buildFooter(BuildContext context, bool isDark) {
    return Center(
      child: Column(
        children: [
          Container(
            height: 1,
            width: 100,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.transparent,
                  (isDark ? Colors.white : Colors.black).withOpacity(0.2),
                  Colors.transparent,
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          GestureDetector(
            onTap: () => _launchURL('https://radiostreambo.com'),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              decoration: BoxDecoration(
                color: isDark
                    ? Colors.white.withOpacity(0.05)
                    : Colors.black.withOpacity(0.03),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: AppColors.highlightDark.withOpacity(0.3),
                  width: 1,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.code,
                    size: 16,
                    color: AppColors.highlightDark,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Realizado por ',
                    style: TextStyle(
                      fontSize: 12,
                      color: isDark
                          ? AppColors.textSecondaryDark
                          : AppColors.textSecondaryLight,
                    ),
                  ),
                  Text(
                    'radiostreambo.com',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: AppColors.highlightDark,
                      decoration: TextDecoration.none,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '© ${DateTime.now().year} Studio94',
            style: TextStyle(
              fontSize: 11,
              color: isDark
                  ? AppColors.textSecondaryDark.withOpacity(0.6)
                  : AppColors.textSecondaryLight.withOpacity(0.6),
            ),
          ),
        ],
      ),
    );
  }

  String _getQualityLabel(String quality) {
    switch (quality) {
      case AppConstants.qualityHigh:
        return 'Alta';
      case AppConstants.qualityMedium:
        return 'Media';
      case AppConstants.qualityLow:
        return 'Baja';
      default:
        return quality;
    }
  }

  String _getThemeLabel(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return 'Claro';
      case ThemeMode.dark:
        return 'Oscuro';
      default:
        return 'Automático';
    }
  }

  void _showQualityDialog(BuildContext context, RadioProvider radioProvider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Calidad de Streaming'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildQualityOption(
                context, radioProvider, 'Alta', AppConstants.qualityHigh),
            _buildQualityOption(
                context, radioProvider, 'Media', AppConstants.qualityMedium),
            _buildQualityOption(
                context, radioProvider, 'Baja', AppConstants.qualityLow),
          ],
        ),
      ),
    );
  }

  Widget _buildQualityOption(BuildContext context, RadioProvider radioProvider,
      String label, String quality) {
    final isSelected = radioProvider.streamQuality == quality;
    return ListTile(
      leading: Icon(
          isSelected
              ? Icons.radio_button_checked
              : Icons.radio_button_unchecked,
          color: isSelected ? AppColors.highlightDark : null),
      title: Text(label),
      onTap: () {
        radioProvider.setStreamQuality(quality);
        Navigator.pop(context);
      },
    );
  }

  void _showThemeDialog(BuildContext context, RadioProvider radioProvider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Tema'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildThemeOption(context, radioProvider, 'Claro', ThemeMode.light),
            _buildThemeOption(context, radioProvider, 'Oscuro', ThemeMode.dark),
            _buildThemeOption(
                context, radioProvider, 'Automático', ThemeMode.system),
          ],
        ),
      ),
    );
  }

  Widget _buildThemeOption(BuildContext context, RadioProvider radioProvider,
      String label, ThemeMode mode) {
    final isSelected = radioProvider.themeMode == mode;
    return ListTile(
      leading: Icon(
          isSelected
              ? Icons.radio_button_checked
              : Icons.radio_button_unchecked,
          color: isSelected ? AppColors.highlightDark : null),
      title: Text(label),
      onTap: () {
        radioProvider.setThemeMode(mode);
        Navigator.pop(context);
      },
    );
  }

  void _showLanguageDialog(BuildContext context, RadioProvider radioProvider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Idioma'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildLanguageOption(context, radioProvider, 'Español', 'es'),
            _buildLanguageOption(context, radioProvider, 'English', 'en'),
          ],
        ),
      ),
    );
  }

  Widget _buildLanguageOption(BuildContext context, RadioProvider radioProvider,
      String label, String lang) {
    final isSelected = radioProvider.language == lang;
    return ListTile(
      leading: Icon(
          isSelected
              ? Icons.radio_button_checked
              : Icons.radio_button_unchecked,
          color: isSelected ? AppColors.highlightDark : null),
      title: Text(label),
      onTap: () {
        radioProvider.setLanguage(lang);
        Navigator.pop(context);
      },
    );
  }

  Future<void> _launchURL(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }
}
