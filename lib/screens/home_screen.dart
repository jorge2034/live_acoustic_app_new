import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:share_plus/share_plus.dart';
import 'package:marquee/marquee.dart';
import '../providers/radio_provider.dart';
import '../constants/app_colors.dart';
import '../constants/app_constants.dart';
import '../widgets/equalizer_animation.dart';

/// Pantalla principal con el reproductor de radio
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  /// Ancho máximo del bloque del reproductor (en tablet no se estira más)
  static const double _maxPlayerWidth = 420;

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
              _buildAppBar(context, isDark),
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: _maxPlayerWidth),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const SizedBox(height: 20),
                          _buildSongInfo(radioProvider, isDark),
                          const SizedBox(height: 30),
                          _buildEqualizerSection(radioProvider),
                          const SizedBox(height: 30),
                          _buildMainControls(radioProvider, isDark),
                          const SizedBox(height: 40),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAppBar(BuildContext context, bool isDark) {
    final radioProvider = Provider.of<RadioProvider>(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Logo
          Align(
            alignment: Alignment.centerLeft,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.asset(AppConstants.appLogo, width: 35, height: 35),
            ),
          ),
          // Título centrado
          Center(
            child: Text(
              AppConstants.appName,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: isDark
                    ? AppColors.textPrimaryDark
                    : AppColors.textPrimaryLight,
              ),
            ),
          ),
          // Botón del temporizador alineado a la derecha
          Align(
            alignment: Alignment.centerRight,
            child: Stack(
              children: [
                IconButton(
                  icon: Icon(
                    radioProvider.hasSleepTimer
                        ? Icons.timer
                        : Icons.timer_outlined,
                    color: radioProvider.hasSleepTimer
                        ? AppColors.highlightDark
                        : (isDark
                            ? AppColors.textPrimaryDark
                            : AppColors.textPrimaryLight),
                  ),
                  onPressed: () {
                    _showSleepTimerDialog(context, radioProvider);
                  },
                ),
                // Badge para indicar que el temporizador está activo
                if (radioProvider.hasSleepTimer)
                  Positioned(
                    right: 8,
                    top: 8,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: AppColors.highlightDark,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.highlightDark.withOpacity(0.5),
                            blurRadius: 4,
                            spreadRadius: 1,
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStationLogo(BuildContext context) {
    return Container(
      width: 150,
      height: 150,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.highlightDark.withOpacity(0.2),
        boxShadow: [
          BoxShadow(
            color: AppColors.highlightDark.withOpacity(0.3),
            blurRadius: 30,
            spreadRadius: 5,
          ),
        ],
      ),
      child: const Center(
        child: Icon(
          Icons.radio,
          size: 80,
          color: AppColors.highlightDark,
        ),
      ),
    );
  }

  Widget _buildEqualizerSection(RadioProvider radioProvider) {
    return SizedBox(
      height: 120,
      child: Center(
        child: radioProvider.isPlaying
            ? const EqualizerAnimation(
                isPlaying: true,
                barCount: 7,
                barWidth: 5,
                barSpacing: 6,
              )
            : Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                decoration: BoxDecoration(
                  color: AppColors.highlightDark.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'Radio en Pausa',
                  style: TextStyle(
                    fontSize: 16,
                    color: AppColors.textSecondaryDark,
                  ),
                ),
              ),
      ),
    );
  }

  Widget _buildSongInfo(RadioProvider radioProvider, bool isDark) {
    final song = radioProvider.currentSong;

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 500),
      transitionBuilder: (Widget child, Animation<double> animation) {
        return FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.1),
              end: Offset.zero,
            ).animate(CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
            )),
            child: child,
          ),
        );
      },
      child: Container(
        key: ValueKey(song?.id ?? 'empty'),
        margin: const EdgeInsets.symmetric(horizontal: 20),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isDark
                ? [
                    Colors.white.withOpacity(0.08),
                    Colors.white.withOpacity(0.03),
                  ]
                : [
                    Colors.white.withOpacity(0.9),
                    Colors.white.withOpacity(0.6),
                  ],
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isDark
                ? Colors.white.withOpacity(0.15)
                : Colors.white.withOpacity(0.5),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: isDark
                  ? Colors.black.withOpacity(0.3)
                  : AppColors.highlightDark.withOpacity(0.1),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
            BoxShadow(
              color: AppColors.highlightDark.withOpacity(0.05),
              blurRadius: 40,
              offset: const Offset(0, 16),
            ),
          ],
        ),
        child: Column(
          children: [
            // Portada del álbum con efectos mejorados
            if (song?.albumArt != null)
              _buildAlbumArt(song!.albumArt ?? AppConstants.appLogo, isDark)
            else
              _buildDefaultAlbumArt(isDark),

            const SizedBox(height: 16),

            // Separador decorativo
            _buildDivider(isDark),

            const SizedBox(height: 12),

            // Título de la canción
            radioProvider.isLoadingSong
                ? _buildLoadingShimmer(180, 24, isDark)
                : _buildAnimatedText(
                    text: song?.title ?? 'Studio94 Radio',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: isDark
                          ? AppColors.textPrimaryDark
                          : AppColors.textPrimaryLight,
                      letterSpacing: 0.3,
                      height: 1.2,
                    ),
                    maxWidth: MediaQuery.of(context).size.width - 80,
                  ),

            const SizedBox(height: 8),

            // Artista con ícono
            radioProvider.isLoadingSong
                ? _buildLoadingShimmer(130, 18, isDark)
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.person_rounded,
                        size: 16,
                        color: AppColors.highlightDark.withOpacity(0.8),
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: _buildAnimatedText(
                          text: song?.artist ?? 'En Vivo',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: isDark
                                ? AppColors.textSecondaryDark
                                : AppColors.textSecondaryLight,
                            letterSpacing: 0.2,
                          ),
                          maxWidth: MediaQuery.of(context).size.width - 120,
                        ),
                      ),
                    ],
                  ),

            const SizedBox(height: 10),

            // Badge "En vivo" o "Ahora Sonando"
            _buildLiveBadge(radioProvider.isPlaying, isDark),
          ],
        ),
      ),
    );
  }

  Widget _buildAlbumArt(String imageUrl, bool isDark) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Transform.scale(
          scale: 0.8 + (0.2 * value),
          child: Opacity(
            opacity: value,
            child: child,
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: AppColors.highlightDark.withOpacity(0.3),
              blurRadius: 30,
              spreadRadius: 0,
              offset: const Offset(0, 10),
            ),
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 20,
              spreadRadius: -5,
              offset: const Offset(0, 15),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Stack(
            children: [
              CachedNetworkImage(
                imageUrl: imageUrl,
                width: 160,
                height: 160,
                fit: BoxFit.cover,
                placeholder: (context, url) => Container(
                  width: 160,
                  height: 160,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppColors.highlightDark.withOpacity(0.3),
                        AppColors.highlightLight.withOpacity(0.3),
                      ],
                    ),
                  ),
                  child: const Center(
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  ),
                ),
                errorWidget: (context, url, error) => Container(
                  width: 160,
                  height: 160,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppColors.highlightDark.withOpacity(0.5),
                        AppColors.highlightLight.withOpacity(0.5),
                      ],
                    ),
                  ),
                  child: Icon(
                    Icons.music_note_rounded,
                    size: 60,
                    color: Colors.white.withOpacity(0.8),
                  ),
                ),
              ),
              // Overlay con brillo sutil
              Container(
                width: 160,
                height: 160,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Colors.white.withOpacity(0.2),
                      Colors.transparent,
                      Colors.black.withOpacity(0.1),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDefaultAlbumArt(bool isDark) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Transform.scale(
          scale: 0.8 + (0.2 * value),
          child: Opacity(opacity: value, child: child),
        );
      },
      child: Container(
        width: 160,
        height: 160,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppColors.highlightDark,
              AppColors.highlightLight,
            ],
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.highlightDark.withOpacity(0.5),
              blurRadius: 30,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Image.asset(
            AppConstants.appLogo,
            fit: BoxFit.cover,
          ),
        ),
      ),
    );
  }

  Widget _buildDivider(bool isDark) {
    return Container(
      height: 2,
      width: 60,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.transparent,
            AppColors.highlightDark.withOpacity(0.5),
            Colors.transparent,
          ],
        ),
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }

  Widget _buildLoadingShimmer(double width, double height, bool isDark) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 1500),
      curve: Curves.easeInOut,
      builder: (context, value, child) {
        return Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment(-1.0 + (2.0 * value), 0),
              end: Alignment(1.0 + (2.0 * value), 0),
              colors: [
                isDark
                    ? Colors.white.withOpacity(0.05)
                    : Colors.black.withOpacity(0.05),
                isDark
                    ? Colors.white.withOpacity(0.15)
                    : Colors.black.withOpacity(0.15),
                isDark
                    ? Colors.white.withOpacity(0.05)
                    : Colors.black.withOpacity(0.05),
              ],
            ),
            borderRadius: BorderRadius.circular(8),
          ),
        );
      },
      onEnd: () {
        setState(() {}); // Repetir la animación
      },
    );
  }

  Widget _buildAnimatedText({
    required String text,
    required TextStyle style,
    required double maxWidth,
  }) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeOut,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 10 * (1 - value)),
            child: child,
          ),
        );
      },
      child: _buildMarqueeText(
        text: text,
        style: style,
        maxWidth: maxWidth,
      ),
    );
  }

  Widget _buildLiveBadge(bool isPlaying, bool isDark) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isPlaying
              ? [
                  AppColors.highlightDark,
                  AppColors.highlightLight,
                ]
              : [
                  Colors.grey.withOpacity(0.3),
                  Colors.grey.withOpacity(0.2),
                ],
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: isPlaying
            ? [
                BoxShadow(
                  color: AppColors.highlightDark.withOpacity(0.4),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ]
            : [],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isPlaying)
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0.0, end: 1.0),
              duration: const Duration(milliseconds: 1000),
              builder: (context, value, child) {
                return Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withOpacity(0.5 + (0.5 * value)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.white.withOpacity(0.8 * value),
                        blurRadius: 6,
                        spreadRadius: 1,
                      ),
                    ],
                  ),
                );
              },
              onEnd: () {
                setState(() {}); // Repetir la animación
              },
            )
          else
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.5),
              ),
            ),
          const SizedBox(width: 6),
          Text(
            isPlaying ? '● EN VIVO' : 'DETENIDO',
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              letterSpacing: 1.0,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMainControls(RadioProvider radioProvider, bool isDark) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Botón de Stop
        Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isDark
                ? Colors.white.withOpacity(0.1)
                : Colors.black.withOpacity(0.05),
          ),
          child: IconButton(
            icon: const Icon(Icons.stop),
            iconSize: 32,
            color:
                isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
            onPressed: radioProvider.isPlaying || radioProvider.isPaused
                ? () => radioProvider.stop()
                : null,
          ),
        ),

        const SizedBox(width: 30),

        // Botón Play/Pause principal
        GestureDetector(
          onTap: () => radioProvider.togglePlayPause(),
          child: Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                colors: [AppColors.highlightDark, AppColors.highlightLight],
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.highlightDark.withOpacity(0.5),
                  blurRadius: 20,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: radioProvider.isBuffering
                ? const Center(
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 3,
                    ),
                  )
                : Icon(
                    radioProvider.isPlaying ? Icons.pause : Icons.play_arrow,
                    size: 40,
                    color: Colors.white,
                  ),
          ),
        ),

        const SizedBox(width: 30),

        // Botón de compartir
        Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isDark
                ? Colors.white.withOpacity(0.1)
                : Colors.black.withOpacity(0.05),
          ),
          child: IconButton(
            icon: const Icon(Icons.share),
            iconSize: 28,
            color:
                isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
            onPressed: () => _shareSong(radioProvider),
          ),
        ),
      ],
    );
  }

  Widget _buildVolumeControl(RadioProvider radioProvider, bool isDark) {
    final volumePercentage = (radioProvider.volume * 100).round();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: BoxDecoration(
          color: isDark
              ? Colors.white.withOpacity(0.05)
              : Colors.black.withOpacity(0.03),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isDark
                ? Colors.white.withOpacity(0.1)
                : Colors.black.withOpacity(0.05),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            // Indicador de porcentaje de volumen
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(
                      _getVolumeIcon(radioProvider.volume),
                      color: AppColors.highlightDark,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Volumen',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: isDark
                            ? AppColors.textPrimaryDark
                            : AppColors.textPrimaryLight,
                      ),
                    ),
                  ],
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppColors.highlightDark.withOpacity(0.2),
                        AppColors.highlightLight.withOpacity(0.2),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppColors.highlightDark.withOpacity(0.3),
                    ),
                  ),
                  child: Text(
                    '$volumePercentage%',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppColors.highlightDark,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            // Control de volumen mejorado
            Row(
              children: [
                // Botón para disminuir volumen
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () {
                      final newVolume =
                          (radioProvider.volume - 0.1).clamp(0.0, 1.0);
                      radioProvider.setVolume(newVolume);
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: isDark
                            ? Colors.white.withOpacity(0.05)
                            : Colors.black.withOpacity(0.03),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.volume_down_rounded,
                        color: isDark
                            ? AppColors.textSecondaryDark
                            : AppColors.textSecondaryLight,
                        size: 24,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                // Slider mejorado
                Expanded(
                  child: SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                      activeTrackColor: AppColors.highlightDark,
                      inactiveTrackColor: isDark
                          ? Colors.white.withOpacity(0.1)
                          : Colors.black.withOpacity(0.1),
                      thumbColor: Colors.white,
                      overlayColor: AppColors.highlightDark.withOpacity(0.2),
                      thumbShape:
                          const RoundSliderThumbShape(enabledThumbRadius: 10),
                      trackHeight: 6,
                      overlayShape:
                          const RoundSliderOverlayShape(overlayRadius: 20),
                    ),
                    child: Slider(
                      value: radioProvider.volume,
                      min: 0.0,
                      max: 1.0,
                      onChanged: (value) => radioProvider.setVolume(value),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                // Botón para aumentar volumen
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () {
                      final newVolume =
                          (radioProvider.volume + 0.1).clamp(0.0, 1.0);
                      radioProvider.setVolume(newVolume);
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: isDark
                            ? Colors.white.withOpacity(0.05)
                            : Colors.black.withOpacity(0.03),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.volume_up_rounded,
                        color: isDark
                            ? AppColors.textSecondaryDark
                            : AppColors.textSecondaryLight,
                        size: 24,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  IconData _getVolumeIcon(double volume) {
    if (volume == 0) {
      return Icons.volume_off_rounded;
    } else if (volume < 0.3) {
      return Icons.volume_mute_rounded;
    } else if (volume < 0.7) {
      return Icons.volume_down_rounded;
    } else {
      return Icons.volume_up_rounded;
    }
  }

  Widget _buildSecondaryActions(
      BuildContext context, RadioProvider radioProvider, bool isDark) {
    final song = radioProvider.currentSong;
    final isFavorite = song != null && radioProvider.isFavorite(song.id);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          // Temporizador
          _buildActionButton(
            icon: Icons.timer,
            label: 'Temporizador',
            isActive: radioProvider.hasSleepTimer,
            isDark: isDark,
            onTap: () => _showSleepTimerDialog(context, radioProvider),
          ),

          // Favorito
          _buildActionButton(
            icon: isFavorite ? Icons.favorite : Icons.favorite_border,
            label: 'Favorito',
            isActive: isFavorite,
            isDark: isDark,
            onTap: song != null
                ? () => radioProvider.toggleFavorite(song.id)
                : null,
          ),

          // Calidad
          _buildActionButton(
            icon: Icons.high_quality,
            label: 'Calidad',
            isActive: false,
            isDark: isDark,
            onTap: () => _showQualityDialog(context, radioProvider),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required bool isActive,
    required bool isDark,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(15),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isActive
              ? AppColors.highlightDark.withOpacity(0.2)
              : (isDark
                  ? Colors.white.withOpacity(0.05)
                  : Colors.black.withOpacity(0.03)),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: isActive
                ? AppColors.highlightDark
                : (isDark
                    ? Colors.white.withOpacity(0.1)
                    : Colors.black.withOpacity(0.05)),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: isActive
                  ? AppColors.highlightDark
                  : (isDark
                      ? AppColors.textSecondaryDark
                      : AppColors.textSecondaryLight),
              size: 24,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: isActive
                    ? AppColors.highlightDark
                    : (isDark
                        ? AppColors.textSecondaryDark
                        : AppColors.textSecondaryLight),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _shareSong(RadioProvider radioProvider) {
    final song = radioProvider.currentSong;
    if (song != null) {
      Share.share(
        'Estoy escuchando "${song.title}" de ${song.artist} en Studio94 Radio!',
      );
    } else {
      Share.share('Estoy escuchando Studio94 Radio!');
    }
  }

  void _showSleepTimerDialog(
      BuildContext context, RadioProvider radioProvider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Temporizador de Apagado'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (radioProvider.hasSleepTimer)
              ListTile(
                leading: const Icon(Icons.cancel, color: Colors.red),
                title: const Text('Cancelar temporizador'),
                onTap: () {
                  radioProvider.cancelSleepTimer();
                  Navigator.pop(context);
                },
              ),
            ...AppConstants.timerOptions.map((minutes) => ListTile(
                  leading: const Icon(Icons.timer),
                  title: Text('$minutes minutos'),
                  onTap: () {
                    radioProvider.setSleepTimer(minutes);
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content:
                            Text('La radio se apagará en $minutes minutos'),
                        duration: const Duration(seconds: 2),
                      ),
                    );
                  },
                )),
          ],
        ),
      ),
    );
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
              context,
              radioProvider,
              'Alta',
              AppConstants.qualityHigh,
            ),
            _buildQualityOption(
              context,
              radioProvider,
              'Media',
              AppConstants.qualityMedium,
            ),
            _buildQualityOption(
              context,
              radioProvider,
              'Baja',
              AppConstants.qualityLow,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQualityOption(
    BuildContext context,
    RadioProvider radioProvider,
    String label,
    String quality,
  ) {
    final isSelected = radioProvider.streamQuality == quality;
    return ListTile(
      leading: Icon(
        isSelected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
        color: isSelected ? AppColors.highlightDark : null,
      ),
      title: Text(label),
      onTap: () {
        radioProvider.setStreamQuality(quality);
        Navigator.pop(context);
      },
    );
  }

  /// Widget que muestra texto con efecto marquesina si es demasiado largo
  Widget _buildMarqueeText({
    required String text,
    required TextStyle style,
    required double maxWidth,
  }) {
    // Calcular el ancho aproximado del texto
    final textPainter = TextPainter(
      text: TextSpan(text: text, style: style),
      maxLines: 1,
      textDirection: TextDirection.ltr,
    )..layout();

    final textWidth = textPainter.width;

    // Si el texto es más largo que el ancho disponible, usar marquee
    if (textWidth > maxWidth) {
      return SizedBox(
        height: style.fontSize! * 1.5,
        child: Marquee(
          text: text,
          style: style,
          scrollAxis: Axis.horizontal,
          crossAxisAlignment: CrossAxisAlignment.center,
          blankSpace: 50.0,
          velocity: 30.0,
          pauseAfterRound: const Duration(seconds: 1),
          startPadding: 10.0,
          accelerationDuration: const Duration(seconds: 1),
          accelerationCurve: Curves.linear,
          decelerationDuration: const Duration(milliseconds: 500),
          decelerationCurve: Curves.easeOut,
        ),
      );
    } else {
      // Si el texto cabe, mostrar Text normal centrado
      return Text(
        text,
        style: style,
        textAlign: TextAlign.center,
        maxLines: 1,
      );
    }
  }
}
