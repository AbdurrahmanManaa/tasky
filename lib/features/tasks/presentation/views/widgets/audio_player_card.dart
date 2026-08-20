import 'dart:io';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:tasky/core/helpers/format_file_size.dart';
import 'package:tasky/core/utils/app_colors.dart';
import 'package:tasky/core/widgets/custom_container.dart';

class AudioPlayerCard extends StatefulWidget {
  final String filePath;
  final String? fileName;
  final int? fileSizeBytes;
  final VoidCallback? onDelete;

  const AudioPlayerCard({
    super.key,
    required this.filePath,
    this.fileName,
    this.fileSizeBytes,
    this.onDelete,
  });

  @override
  State<AudioPlayerCard> createState() => _AudioPlayerCardState();
}

class _AudioPlayerCardState extends State<AudioPlayerCard> {
  late AudioPlayer _audioPlayer;
  Duration _duration = Duration.zero;
  Duration _position = Duration.zero;
  bool _isPlaying = false;
  String _fileSizeStr = "0 B";

  bool get _isUrl =>
      widget.filePath.startsWith('http://') ||
      widget.filePath.startsWith('https://');

  @override
  void initState() {
    super.initState();
    _audioPlayer = AudioPlayer();
    _initAudio();
  }

  Future<void> _initAudio() async {
    if (widget.fileSizeBytes != null && widget.fileSizeBytes! > 0) {
      _fileSizeStr = formatFileSize(widget.fileSizeBytes);
    } else if (!_isUrl) {
      final file = File(widget.filePath);
      if (await file.exists()) {
        final bytes = await file.length();
        if (mounted) {
          setState(() => _fileSizeStr = formatFileSize(bytes));
        }
      }
    }

    try {
      final Duration? duration;
      if (_isUrl) {
        duration = await _audioPlayer.setUrl(widget.filePath);
      } else {
        duration = await _audioPlayer.setFilePath(widget.filePath);
      }

      if (mounted) {
        setState(() => _duration = duration ?? Duration.zero);
      }
    } catch (e) {
      debugPrint("Error loading audio source: $e");
    }

    _audioPlayer.positionStream.listen((p) {
      if (mounted) setState(() => _position = p);
    });

    _audioPlayer.playerStateStream.listen((state) {
      if (mounted) {
        setState(() {
          _isPlaying = state.playing;
          if (state.processingState == ProcessingState.completed) {
            _isPlaying = false;
            _audioPlayer.seek(Duration.zero);
            _audioPlayer.pause();
          }
        });
      }
    });
  }

  String _formatDuration(Duration d) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final minutes = twoDigits(d.inMinutes.remainder(60));
    final seconds = twoDigits(d.inSeconds.remainder(60));
    return '$minutes:$seconds';
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.fileName ?? widget.filePath.split('/').last;
    final colors = context.color;

    return CustomContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconButton.filled(
                style: IconButton.styleFrom(backgroundColor: colors.primary),
                onPressed: () async {
                  if (_isPlaying) {
                    await _audioPlayer.pause();
                  } else {
                    await _audioPlayer.play();
                  }
                },
                icon: Icon(
                  _isPlaying ? Icons.pause : Icons.play_arrow,
                  color: colors.iconPrimary,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 14, color: colors.textPrimary),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _fileSizeStr,
                      style: TextStyle(color: colors.textMuted, fontSize: 12),
                    ),
                  ],
                ),
              ),
              if (widget.onDelete != null)
                IconButton(
                  icon: Icon(Icons.delete_outline, color: colors.error),
                  onPressed: widget.onDelete,
                ),
            ],
          ),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 3,
              activeTrackColor: colors.primary,
              thumbColor: colors.primary,
              overlayColor: colors.primary.withAlpha(32),
              inactiveTrackColor: colors.primary.withAlpha(64),
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
              overlayShape: const RoundSliderOverlayShape(overlayRadius: 12),
            ),
            child: Slider(
              value: _position.inMilliseconds.toDouble().clamp(
                0.0,
                _duration.inMilliseconds.toDouble(),
              ),
              max: _duration.inMilliseconds.toDouble() > 0
                  ? _duration.inMilliseconds.toDouble()
                  : 1.0,
              onChanged: (val) {
                _audioPlayer.seek(Duration(milliseconds: val.toInt()));
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text(
              '${_formatDuration(_position)} / ${_formatDuration(_duration)}',
              style: TextStyle(fontSize: 12, color: colors.textMuted),
            ),
          ),
        ],
      ),
    );
  }
}
