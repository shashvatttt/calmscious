import 'package:get/get.dart';
import 'package:audioplayers/audioplayers.dart';
import '../data/models/music_model.dart';
import '../data/network/api_provider.dart';

class MusicController extends GetxController {
  final ApiProvider _apiProvider = Get.find<ApiProvider>();
  final AudioPlayer _audioPlayer = AudioPlayer();

  final RxList<MusicModel> musicList = <MusicModel>[].obs;
  final RxBool isLoading = false.obs;
  final Rx<MusicModel?> currentPlaying = Rx<MusicModel?>(null);
  final Rx<PlayerState> playerState = PlayerState.stopped.obs;
  final Rx<Duration> duration = Duration.zero.obs;
  final Rx<Duration> position = Duration.zero.obs;

  @override
  void onInit() {
    super.onInit();
    fetchMusic();

    // Listen to player state changes
    _audioPlayer.onPlayerStateChanged.listen((state) {
      playerState.value = state;
    });

    // Listen to duration changes
    _audioPlayer.onDurationChanged.listen((d) {
      duration.value = d;
    });

    // Listen to position changes
    _audioPlayer.onPositionChanged.listen((p) {
      position.value = p;
    });

    // Listen to completion
    _audioPlayer.onPlayerComplete.listen((event) {
      playerState.value = PlayerState.completed;
      position.value = Duration.zero;
    });
  }

  @override
  void onClose() {
    _audioPlayer.dispose();
    super.onClose();
  }

  Future<void> fetchMusic() async {
    try {
      isLoading.value = true;
      final response = await _apiProvider.getMusic();
      if (response.statusCode == 200) {
        final List data = response.data;
        musicList.assignAll(data.map((e) => MusicModel.fromJson(e)).toList());
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch music: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> playMusic(MusicModel music) async {
    try {
      if (currentPlaying.value?.id == music.id && playerState.value == PlayerState.playing) {
        await _audioPlayer.pause();
        return;
      }

      if (currentPlaying.value?.id == music.id && playerState.value == PlayerState.paused) {
        await _audioPlayer.resume();
        return;
      }

      await _audioPlayer.stop();
      currentPlaying.value = music;
      await _audioPlayer.play(UrlSource(music.url));
    } catch (e) {
      Get.snackbar('Error', 'Failed to play music: $e');
    }
  }

  Future<void> pauseMusic() async {
    await _audioPlayer.pause();
  }

  Future<void> stopMusic() async {
    await _audioPlayer.stop();
    currentPlaying.value = null;
  }

  void seek(Duration p) {
    _audioPlayer.seek(p);
  }

  String formatDuration(Duration d) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final minutes = twoDigits(d.inMinutes.remainder(60));
    final seconds = twoDigits(d.inSeconds.remainder(60));
    return "$minutes:$seconds";
  }
}
