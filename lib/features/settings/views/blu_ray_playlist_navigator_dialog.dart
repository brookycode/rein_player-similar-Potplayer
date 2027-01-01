import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:rein_player/features/playback/controller/native_playback_backend_controller.dart';
import 'package:rein_player/features/playback/models/blu_ray_playlist_info.dart';
import 'package:rein_player/utils/constants/rp_colors.dart';
import 'package:rein_player/utils/localization/locale_keys.dart';

class BluRayPlaylistNavigatorDialog extends StatefulWidget {
  const BluRayPlaylistNavigatorDialog({
    required this.devicePath,
    required this.minimumTitleLengthSeconds,
    super.key,
  });

  final String devicePath;
  final int minimumTitleLengthSeconds;

  @override
  State<BluRayPlaylistNavigatorDialog> createState() =>
      _BluRayPlaylistNavigatorDialogState();
}

class _BluRayPlaylistNavigatorDialogState
    extends State<BluRayPlaylistNavigatorDialog> {
  late final Future<List<BluRayPlaylistInfo>> _playlists;

  @override
  void initState() {
    super.initState();
    _playlists = NativePlaybackBackendController.to.listBluRayPlaylists(
      devicePath: widget.devicePath,
      minimumTitleLengthSeconds: widget.minimumTitleLengthSeconds,
    );
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    backgroundColor: RpColors.gray_900,
    title: Text(
      LocaleKeys.linuxBluRayPlaylistNavigatorTitle.tr,
      style: const TextStyle(color: RpColors.white),
    ),
    content: SizedBox(
      width: 460,
      height: 360,
      child: FutureBuilder<List<BluRayPlaylistInfo>>(
        future: _playlists,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Text(
                LocaleKeys.linuxBluRayPlaylistNavigatorFailed.trParams({
                  'error': snapshot.error.toString(),
                }),
                style: const TextStyle(color: RpColors.white_300),
                textAlign: TextAlign.center,
              ),
            );
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final playlists = [...snapshot.data!]
            ..sort((first, second) {
              if (first.isMainTitle != second.isMainTitle) {
                return first.isMainTitle ? -1 : 1;
              }
              return second.durationSeconds.compareTo(first.durationSeconds);
            });
          if (playlists.isEmpty) {
            return Center(
              child: Text(
                LocaleKeys.linuxBluRayPlaylistNavigatorEmpty.tr,
                style: const TextStyle(color: RpColors.white_300),
              ),
            );
          }
          return ListView.builder(
            itemCount: playlists.length,
            itemBuilder: (context, index) {
              final playlist = playlists[index];
              final duration = _formatDuration(playlist.duration);
              return ListTile(
                dense: true,
                leading: const Icon(
                  Icons.movie_outlined,
                  color: RpColors.white_300,
                ),
                title: Text(
                  LocaleKeys.linuxBluRayPlaylistNavigatorItem.trParams({
                    'id': playlist.formattedPlaylistId,
                  }),
                  style: const TextStyle(color: RpColors.white),
                ),
                subtitle: Text(
                  '$duration · ${playlist.chapterCount} chapters · '
                  '${playlist.clipCount} clips'
                  '${playlist.isMainTitle ? ' · ${LocaleKeys.linuxBluRayMainTitle.tr}' : ''}',
                  style: const TextStyle(color: RpColors.white_300),
                ),
                onTap: () => Navigator.of(context).pop(playlist),
              );
            },
          );
        },
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: Text(LocaleKeys.cancel.tr),
      ),
    ],
  );

  String _formatDuration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    final seconds = duration.inSeconds.remainder(60);
    return [
      if (hours > 0) hours.toString().padLeft(2, '0'),
      minutes.toString().padLeft(2, '0'),
      seconds.toString().padLeft(2, '0'),
    ].join(':');
  }
}
