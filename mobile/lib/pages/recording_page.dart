import 'package:audio_service/audio_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:radioaktywne/components/ra_image.dart';
import 'package:radioaktywne/components/ra_playbutton.dart';
import 'package:radioaktywne/components/ra_player/ra_player_handler.dart';
import 'package:radioaktywne/components/ra_player/ra_player_recources.dart';
import 'package:radioaktywne/extensions/extensions.dart';
import 'package:radioaktywne/models/recording_info.dart';
import 'package:radioaktywne/pages/templates/ra_page_template.dart';
import 'package:radioaktywne/resources/fetch_utils.dart';
import 'package:radioaktywne/resources/ra_links.dart';
import 'package:radioaktywne/resources/resources.dart';
import 'package:radioaktywne/state/audio_handler_cubit.dart';

/// Page displaying a single recording.
class RecordingPage extends StatelessWidget {
  const RecordingPage({super.key, required this.id});

  final int id;

  Uri get _recordingUri =>
      Uri.https(RaApi.baseUrl, '${RaApi.endpoints.recording}/$id');

  Future<void> _playButtonAction(
    BuildContext context,
    RaPlayerHandler audioHandler,
    MediaKind mediaKind,
    Recording recording,
    bool isCurrent,
    bool isPlaying,
  ) async {
    switch (mediaKind) {
      case MediaKind.recording:
        if (isCurrent) {
          if (isPlaying) {
            await audioHandler.pause();
          } else {
            await audioHandler.play();
          }
        } else {
          await audioHandler.playMediaItem(
            recording.getMediaItem(context),
            mediaKind: MediaKind.recording,
          );
        }

      case MediaKind.radio:
        await audioHandler.playMediaItem(
          recording.getMediaItem(context),
          mediaKind: MediaKind.recording,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return RaPageTemplate(
      onFetch: () => fetchRAModel<Recording>(
        _recordingUri,
        const RecordingFactory(),
      ),
      itemBuilder: (recording) => RaPageTemplateItem(
        imagePath: recording.imagePath,
        title: recording.title,
        content: recording.description,
      ),
      imageBuilder: (context, recording) => Stack(
        children: [
          Container(
            alignment: Alignment.center,
            foregroundDecoration: const BoxDecoration(
              gradient: RadialGradient(
                colors: [
                  Colors.transparent,
                  Colors.black,
                ],
                radius: 1.6,
              ),
            ),
            child: RAImageWidget(imageUrl: recording.imagePath),
          ),
          BlocBuilder<AudioHandlerCubit, RaPlayerHandler>(
            builder: (context, audioHandler) => ValueListenableBuilder(
              valueListenable: audioHandler.mediaKind,
              builder: (context, mediaKind, _) {
                return StreamBuilder<AudioProcessingState>(
                  stream: audioHandler.playbackState
                      .map((state) => state.processingState)
                      .distinct(),
                  builder: (context, snapshot) {
                    final audioProcessingState =
                        snapshot.data ?? AudioProcessingState.idle;
                    return StreamBuilder(
                      stream: audioHandler.mediaItem.stream,
                      builder: (context, snapshot) {
                        final currentMediaItem =
                            snapshot.data ?? getInitialRadioMediaItem(context);
                        return StreamBuilder<bool>(
                          stream: audioHandler.playing,
                          builder: (context, snapshot) {
                            final isPlaying = snapshot.data ?? false;
                            final isCurrent = currentMediaItem ==
                                recording.getMediaItem(context);
                            return Center(
                              child: RaPlayButton(
                                audioProcessingState: switch (mediaKind) {
                                  MediaKind.radio => AudioProcessingState.idle,
                                  MediaKind.recording => isCurrent
                                      ? audioProcessingState
                                      : AudioProcessingState.idle,
                                },
                                onPressed: () => _playButtonAction(
                                  context,
                                  audioHandler,
                                  mediaKind,
                                  recording,
                                  isCurrent,
                                  isPlaying,
                                ),
                                playing: isPlaying && isCurrent,
                                size: 100,
                              ),
                            );
                          },
                        );
                      },
                    );
                  },
                );
              },
            ),
          ),
          Positioned(
            bottom: 0,
            right: 0,
            child: Container(
              color: context.colors.backgroundDarkSecondary,
              padding: const EdgeInsets.symmetric(
                horizontal: 7,
                vertical: 3,
              ),
              child: Text(
                recording.duration.formattedMinsAndSecs(),
                style: context.textStyles.textSmallWhite,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
