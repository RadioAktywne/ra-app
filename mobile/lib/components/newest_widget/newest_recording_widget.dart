import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:radioaktywne/components/newest_widget/newest_widget_template.dart';
import 'package:radioaktywne/extensions/extensions.dart';
import 'package:radioaktywne/models/recording_info.dart';
import 'package:radioaktywne/resources/fetch_utils.dart';
import 'package:radioaktywne/resources/ra_links.dart';
import 'package:radioaktywne/router/ra_routes.dart';

class NewestRecordingWidget extends StatelessWidget {
  const NewestRecordingWidget({super.key, this.shadowColor});

  final Color? shadowColor;

  @override
  Widget build(BuildContext context) {
    return NewestWidgetTemplate(
      title: context.l10n.newestRecordings,
      fetchData: () => fetchRAModelList<RecordingThumbnail>(
          Uri.https(
            RaApi.baseUrl,
            RaApi.endpoints.recording,
            {'page': 1, 'per_page': nNewestItems}.valuesToString(),
          ),
          const RecordingThumbnailFactory()),
      itemBuilder: (context, recording) => NewestWidgetTemplateItem(
        thumbnailPath: recording.thumbnailPath,
        title: recording.title,
        onClick: () => context.push(RaRoutes.recordingId(recording.id)),
      ),
      shadowColor: shadowColor,
    );
  }
}
