import 'dart:async';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';
import 'package:tasky/core/utils/app_colors.dart';

class RecordDialog extends StatefulWidget {
  const RecordDialog({super.key});

  static Future<String?> show(BuildContext context) {
    return showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const RecordDialog(),
    );
  }

  @override
  State<RecordDialog> createState() => _RecordDialogState();
}

class _RecordDialogState extends State<RecordDialog> {
  late final AudioRecorder _audioRecorder;
  StreamSubscription<Amplitude>? _amplitudeSub;
  Timer? _timer;

  bool _isRecording = false;
  int _recordDurationSeconds = 0;
  static const int _maxDurationSeconds = 300;

  final List<double> _visualizerBars = List.generate(24, (_) => 0.1);

  @override
  void initState() {
    super.initState();
    _audioRecorder = AudioRecorder();
    _startRecording();
  }

  Future<void> _startRecording() async {
    final hasPermission = await _audioRecorder.hasPermission();
    if (!hasPermission) {
      if (mounted) Navigator.pop(context, null);
      return;
    }

    final dir = await getTemporaryDirectory();
    final filePath =
        '${dir.path}/audio_${DateTime.now().toUtc().millisecondsSinceEpoch}.m4a';

    try {
      await _audioRecorder.start(
        const RecordConfig(
          encoder: AudioEncoder.aacLc,
          autoGain: true,
          echoCancel: true,
          noiseSuppress: true,
        ),
        path: filePath,
      );

      _amplitudeSub = _audioRecorder
          .onAmplitudeChanged(const Duration(milliseconds: 80))
          .listen((amplitude) {
            if (!mounted) return;

            final db = amplitude.current.clamp(-60.0, 0.0);
            final normalized = (db + 60.0) / 60.0;

            setState(() {
              _visualizerBars.removeAt(0);
              _visualizerBars.add(normalized.clamp(0.08, 1.0));
            });
          });

      if (mounted) {
        setState(() => _isRecording = true);
        _startTimer();
      }
    } catch (e) {
      debugPrint("Failed to start audio recording: $e");
      if (mounted) Navigator.pop(context, null);
    }
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;

      setState(() {
        _recordDurationSeconds++;
      });

      if (_recordDurationSeconds >= _maxDurationSeconds) {
        _stopAndSave();
      }
    });
  }

  Future<void> _stopAndSave() async {
    _timer?.cancel();
    await _amplitudeSub?.cancel();

    final filePath = await _audioRecorder.stop();
    if (!mounted) return;

    if (filePath != null && filePath.isNotEmpty) {
      Navigator.pop(context, filePath);
    } else {
      Navigator.pop(context, null);
    }
  }

  Future<void> _cancel() async {
    _timer?.cancel();
    await _amplitudeSub?.cancel();
    await _audioRecorder.stop();
    if (mounted) Navigator.pop(context, null);
  }

  String _formatDuration(int totalSeconds) {
    final minutes = (totalSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  @override
  void dispose() {
    _timer?.cancel();
    _amplitudeSub?.cancel();
    _audioRecorder.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.color;
    final isNearLimit = _maxDurationSeconds - _recordDurationSeconds <= 10;

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Row(
        children: [
          Icon(Icons.mic, color: colors.error),
          const SizedBox(width: 8),
          Text(
            context.tr('attachments.recording_audio'),
            style: TextStyle(color: colors.textPrimary),
          ),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 12),
          SizedBox(
            height: 50,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: _visualizerBars.map((heightFactor) {
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 70),
                  margin: const EdgeInsets.symmetric(horizontal: 2.5),
                  width: 4,
                  height: 48 * heightFactor,
                  decoration: BoxDecoration(
                    color: colors.error.withValues(
                      alpha: (heightFactor * 0.8 + 0.2).clamp(0.2, 1.0),
                    ),
                    borderRadius: BorderRadius.circular(4),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            _formatDuration(_recordDurationSeconds),
            style: TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              letterSpacing: 2,
              color: isNearLimit ? colors.error : colors.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            _isRecording
                ? context.tr(
                    'attachments.recording_in_progress',
                    namedArgs: {'minutes': '${_maxDurationSeconds ~/ 60}'},
                  )
                : context.tr('attachments.initializing'),
            style: TextStyle(color: colors.textMuted, fontSize: 13),
          ),
          const SizedBox(height: 12),
        ],
      ),
      actions: [
        TextButton(
          onPressed: _cancel,
          child: Text(
            context.tr('general.cancel'),
            style: TextStyle(color: colors.textPrimary),
          ),
        ),
        ElevatedButton.icon(
          onPressed: _isRecording ? _stopAndSave : null,
          icon: Icon(Icons.stop, color: colors.iconPrimary),
          label: Text(
            context.tr('general.save'),
            style: TextStyle(color: colors.textPrimary),
          ),
          style: ElevatedButton.styleFrom(backgroundColor: colors.error),
        ),
      ],
    );
  }
}
