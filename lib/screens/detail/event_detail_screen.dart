import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:video_player/video_player.dart';
import 'package:audioplayers/audioplayers.dart';
import '../../core/utils/formatters.dart';
import '../../models/event_item.dart';
import '../../services/qr_service.dart';
import '../../services/notification_service.dart';
import '../upload/upload_screen.dart';
import '../map/map_screen.dart';

class EventDetailScreen extends StatefulWidget {
  final EventItem event;

  const EventDetailScreen({super.key, required this.event});

  @override
  State<EventDetailScreen> createState() => _EventDetailScreenState();
}

class _EventDetailScreenState extends State<EventDetailScreen> {
  // ── Video Player ──────────────────────────────────────────
  late VideoPlayerController _videoController;
  bool _videoInitialized = false;
  bool _videoError = false;

  // ── Audio Player ──────────────────────────────────────────
  final AudioPlayer _audioPlayer = AudioPlayer();
  PlayerState _audioState = PlayerState.stopped;
  Duration _audioDuration = Duration.zero;
  Duration _audioPosition = Duration.zero;

  // Sample URLs — ganti dengan asset atau URL real dari Storage
  static const String _sampleVideoUrl =
      'https://zhnxrqncicajonmptfme.supabase.co/storage/v1/object/public/uploads/sample.mp4';
  static const String _sampleAudioUrl =
      'https://zhnxrqncicajonmptfme.supabase.co/storage/v1/object/public/uploads/sample.mp3';

  @override
  void initState() {
    super.initState();
    _initVideo();
    _initAudio();
  }

  Future<void> _initVideo() async {
    _videoController = VideoPlayerController.networkUrl(
      Uri.parse(_sampleVideoUrl),
    );
    try {
      await _videoController.initialize();
      _videoController.addListener(() {
        if (mounted) setState(() {});
      });
      setState(() => _videoInitialized = true);
    } catch (_) {
      setState(() => _videoError = true);
    }
  }

  Future<void> _initAudio() async {
    _audioPlayer.onPlayerStateChanged.listen((state) {
      if (mounted) setState(() => _audioState = state);
    });
    _audioPlayer.onDurationChanged.listen((d) {
      if (mounted) setState(() => _audioDuration = d);
    });
    _audioPlayer.onPositionChanged.listen((p) {
      if (mounted) setState(() => _audioPosition = p);
    });
  }

  Future<void> _toggleAudio() async {
    if (_audioState == PlayerState.playing) {
      await _audioPlayer.pause();
    } else {
      await _audioPlayer.play(UrlSource(_sampleAudioUrl));
    }
  }

  Future<void> _seekAudio(double value) async {
    final position = Duration(seconds: value.toInt());
    await _audioPlayer.seek(position);
  }

  String _formatDuration(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  void _checkIn() {
    NotificationService.instance.addNotification(
      'Check-in berhasil!',
      'Kamu berhasil check-in ke "${widget.event.title}".',
    );
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('✓ Check-in berhasil! Notifikasi dikirim.'),
        backgroundColor: Colors.green,
      ),
    );
  }

  @override
  void dispose() {
    _videoController.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final qrData = QrService.generateCode(widget.event.id);

    return Scaffold(
      appBar: AppBar(title: const Text('Detail Event')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ── Header ─────────────────────────────────────
          Text(widget.event.title,
              style:
                  const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text(widget.event.description),
          const SizedBox(height: 8),
          Row(children: [
            const Icon(Icons.location_on, size: 16, color: Colors.grey),
            const SizedBox(width: 4),
            Text(widget.event.location,
                style: const TextStyle(color: Colors.grey)),
          ]),
          const SizedBox(height: 4),
          Row(children: [
            const Icon(Icons.calendar_today, size: 16, color: Colors.grey),
            const SizedBox(width: 4),
            Text(Formatters.dateTime(widget.event.date),
                style: const TextStyle(color: Colors.grey)),
          ]),

          const SizedBox(height: 20),
          const Divider(),

          // ── QR Check-In ────────────────────────────────
          const Text('QR Check-In',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Center(
            child: QrImageView(data: qrData, size: 180),
          ),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            onPressed: _checkIn,
            icon: const Icon(Icons.check_circle_outline),
            label: const Text('Konfirmasi Check-In'),
          ),

          const SizedBox(height: 20),
          const Divider(),

          // ── Video Player ───────────────────────────────
          const Text('Video Materi',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          if (_videoError)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Row(children: [
                  Icon(Icons.error_outline, color: Colors.orange),
                  SizedBox(width: 8),
                  Expanded(
                      child: Text('Video tidak dapat dimuat di perangkat ini.')),
                ]),
              ),
            )
          else if (!_videoInitialized)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Column(children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 8),
                  Text('Memuat video...', style: TextStyle(fontSize: 13)),
                ]),
              ),
            )
          else
            Column(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: AspectRatio(
                    aspectRatio: _videoController.value.aspectRatio,
                    child: VideoPlayer(_videoController),
                  ),
                ),
                const SizedBox(height: 8),
                VideoProgressIndicator(
                  _videoController,
                  allowScrubbing: true,
                  padding: EdgeInsets.zero,
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.replay_10),
                      onPressed: () {
                        final pos = _videoController.value.position -
                            const Duration(seconds: 10);
                        _videoController.seekTo(pos);
                      },
                    ),
                    IconButton(
                      iconSize: 40,
                      icon: Icon(
                        _videoController.value.isPlaying
                            ? Icons.pause_circle_filled
                            : Icons.play_circle_filled,
                      ),
                      onPressed: () {
                        _videoController.value.isPlaying
                            ? _videoController.pause()
                            : _videoController.play();
                      },
                    ),
                    IconButton(
                      icon: const Icon(Icons.forward_10),
                      onPressed: () {
                        final pos = _videoController.value.position +
                            const Duration(seconds: 10);
                        _videoController.seekTo(pos);
                      },
                    ),
                  ],
                ),
              ],
            ),

          const SizedBox(height: 20),
          const Divider(),

          // ── Audio Player ───────────────────────────────
          const Text('Audio Pengumuman',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Row(
                    children: [
                      const Icon(Icons.audiotrack, color: Colors.deepPurple),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Text('Pengumuman Event',
                            style: TextStyle(fontWeight: FontWeight.w600)),
                      ),
                      IconButton(
                        iconSize: 36,
                        icon: Icon(
                          _audioState == PlayerState.playing
                              ? Icons.pause_circle_filled
                              : Icons.play_circle_filled,
                          color: Colors.deepPurple,
                        ),
                        onPressed: _toggleAudio,
                      ),
                    ],
                  ),
                  if (_audioDuration > Duration.zero) ...[
                    Slider(
                      value: _audioPosition.inSeconds.toDouble(),
                      max: _audioDuration.inSeconds.toDouble(),
                      onChanged: _seekAudio,
                      activeColor: Colors.deepPurple,
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(_formatDuration(_audioPosition),
                            style: const TextStyle(fontSize: 12)),
                        Text(_formatDuration(_audioDuration),
                            style: const TextStyle(fontSize: 12)),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),
          const Divider(),

          // ── Map & Upload ───────────────────────────────
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const MapScreen())),
                  icon: const Icon(Icons.map),
                  label: const Text('Lihat Peta'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const UploadScreen())),
                  icon: const Icon(Icons.upload_file),
                  label: const Text('Upload Bukti'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}