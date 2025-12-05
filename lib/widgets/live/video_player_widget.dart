import 'package:chewie/chewie.dart';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import '../../models/live_event.dart';
import '../common/optimized_image.dart';

/// Wrapper around [Chewie] / [VideoPlayerController] for a live or replay
/// stream. For the mock, we just use a sample video URL if none is provided.
class VideoPlayerWidget extends StatefulWidget {
  const VideoPlayerWidget({super.key, required this.event});

  final LiveEvent event;

  @override
  State<VideoPlayerWidget> createState() => _VideoPlayerWidgetState();
}

class _VideoPlayerWidgetState extends State<VideoPlayerWidget> {
  VideoPlayerController? _videoController;
  ChewieController? _chewieController;
  bool _isInitializing = true;
  String? _error;
  bool _isInitialized = false;
  VoidCallback? _errorListener;

  /// Returns a reliable video URL for demo purposes
  String _getFallbackVideoUrl() {
    return 'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/BigBuckBunny.mp4';
  }

  /// Checks if a URL is valid and not a placeholder
  bool _isValidVideoUrl(String? url) {
    if (url == null || url.isEmpty) return false;
    if (url.contains('example.com')) return false;
    return url.startsWith('http://') || url.startsWith('https://');
  }

  @override
  void initState() {
    super.initState();
    _initPlayer();
  }

  Future<void> _initPlayer() async {
    try {
      _chewieController?.dispose();
      _videoController?.dispose();
      
      setState(() {
        _isInitializing = true;
        _error = null;
        _isInitialized = false;
        _chewieController = null;
        _videoController = null;
      });

      String? url = widget.event.streamUrl;
      if (!_isValidVideoUrl(url)) {
        url = widget.event.replayUrl;
      }
      if (!_isValidVideoUrl(url)) {
        url = _getFallbackVideoUrl();
      }

      if (url == null || url.isEmpty) {
        throw Exception('Aucune URL vidéo disponible');
      }

      debugPrint('Initializing video player with URL: $url');

      final controller = VideoPlayerController.networkUrl(
        Uri.parse(url),
        videoPlayerOptions: VideoPlayerOptions(
          mixWithOthers: true,
          allowBackgroundPlayback: false,
        ),
      );

      _errorListener = () {
        if (controller.value.hasError) {
          debugPrint('Video player error: ${controller.value.errorDescription}');
          if (mounted) {
            setState(() {
              _error = _getErrorMessage(controller.value.errorDescription ?? 'Erreur inconnue');
              _isInitializing = false;
            });
          }
        }
      };
      controller.addListener(_errorListener!);

      await controller.initialize().timeout(
        const Duration(seconds: 20),
        onTimeout: () {
          controller.dispose();
          throw Exception('Timeout: La vidéo met trop de temps à charger');
        },
      );

      if (!mounted) {
        controller.dispose();
        return;
      }

      if (!controller.value.isInitialized) {
        controller.dispose();
        throw Exception('Échec de l\'initialisation du lecteur vidéo');
      }

      final chewie = ChewieController(
        videoPlayerController: controller,
        autoPlay: false,
        looping: true,
        allowFullScreen: true,
        allowMuting: true,
        showControls: true,
        showControlsOnInitialize: true,
        aspectRatio: controller.value.aspectRatio,
        placeholder: _buildThumbnailPlaceholder(context),
        materialProgressColors: ChewieProgressColors(
          playedColor: const Color(0xFF4A9FCC),
          handleColor: const Color(0xFF4A9FCC),
          backgroundColor: Colors.grey[800]!,
          bufferedColor: Colors.grey[600]!,
        ),
        cupertinoProgressColors: ChewieProgressColors(
          playedColor: const Color(0xFF4A9FCC),
          handleColor: const Color(0xFF4A9FCC),
          backgroundColor: Colors.grey[800]!,
          bufferedColor: Colors.grey[600]!,
        ),
        errorBuilder: (context, errorMessage) {
          return Center(
            child: Container(
              padding: const EdgeInsets.all(16),
              margin: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.black87,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.error_outline, size: 48, color: Colors.red),
                  const SizedBox(height: 16),
                  Text(
                    'Erreur de lecture vidéo',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    errorMessage,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.white70,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          );
        },
      );

      if (mounted) {
        setState(() {
          _videoController = controller;
          _chewieController = chewie;
          _isInitializing = false;
          _isInitialized = true;
        });
      } else {
        chewie.dispose();
        controller.dispose();
      }
    } catch (e, stackTrace) {
      debugPrint('Error initializing video player: $e');
      debugPrint('Stack trace: $stackTrace');
      
      if (mounted) {
        _videoController?.dispose();
        _videoController = null;
        _chewieController?.dispose();
        _chewieController = null;

        setState(() {
          _error = _getErrorMessage(e);
          _isInitializing = false;
          _isInitialized = false;
        });
      }
    }
  }

  String _getErrorMessage(dynamic error) {
    final errorString = error.toString().toLowerCase();
    
    if (errorString.contains('src not supported') ||
        errorString.contains('format not supported') ||
        errorString.contains('media_err_src_not_supported')) {
      return 'Format vidéo non supporté.\nEssayez une autre vidéo.';
    }
    
    if (errorString.contains('network') || errorString.contains('timeout')) {
      return 'Erreur réseau: Impossible de charger la vidéo.\nVérifiez votre connexion internet.';
    }
    
    return 'Erreur vidéo: ${error.toString()}';
  }

  @override
  void dispose() {
    _chewieController?.dispose();
    _chewieController = null;
    if (_errorListener != null && _videoController != null) {
      _videoController!.removeListener(_errorListener!);
    }
    _videoController?.dispose();
    _videoController = null;
    _errorListener = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isInitializing) {
      return Stack(
        fit: StackFit.expand,
        children: [
          _buildThumbnailPlaceholder(context),
          const Center(child: CircularProgressIndicator()),
        ],
      );
    }

    if (_error != null) {
      return Stack(
        fit: StackFit.expand,
        children: [
          _buildThumbnailPlaceholder(context),
          Center(
            child: Container(
              padding: const EdgeInsets.all(16),
              margin: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.black87,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.error_outline,
                    size: 48,
                    color: Colors.redAccent,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Erreur de lecture vidéo',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _error!,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.white70,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: () {
                      setState(() {
                        _error = null;
                        _isInitializing = true;
                        _chewieController?.dispose();
                        _videoController?.dispose();
                        _chewieController = null;
                        _videoController = null;
                      });
                      _initPlayer();
                    },
                    icon: const Icon(Icons.refresh),
                    label: const Text('Réessayer'),
                  ),
                ],
              ),
            ),
          ),
        ],
      );
    }

    if (_chewieController == null || !_isInitialized) {
      return Stack(
        fit: StackFit.expand,
        children: [
          _buildThumbnailPlaceholder(context),
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.play_circle_outline,
                  size: 64,
                  color: Colors.white,
                ),
                const SizedBox(height: 16),
                const Text(
                  'Aucune vidéo disponible',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    }

    if (_videoController == null || !_videoController!.value.isInitialized) {
      return Stack(
        fit: StackFit.expand,
        children: [
          _buildThumbnailPlaceholder(context),
          const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircularProgressIndicator(color: Colors.white),
                SizedBox(height: 16),
                Text(
                  'Initialisation du lecteur...',
                  style: TextStyle(color: Colors.white),
                ),
              ],
            ),
          ),
        ],
      );
    }

    return Stack(
      fit: StackFit.expand,
      children: [
        Chewie(controller: _chewieController!),
      ],
    );
  }

  Widget _buildThumbnailPlaceholder(BuildContext context) {
    return Container(
      color: Colors.black,
      child: widget.event.thumbnailUrl.isNotEmpty
          ? OptimizedImage(
              imageUrl: widget.event.thumbnailUrl,
              fit: BoxFit.cover,
            )
          : _buildDefaultPlaceholder(context),
    );
  }

  Widget _buildDefaultPlaceholder(BuildContext context) {
    return Container(
      color: Colors.grey[900],
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.play_circle_outline,
              size: 64,
              color: Colors.white.withOpacity(0.5),
            ),
            const SizedBox(height: 16),
            Text(
              widget.event.title,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

