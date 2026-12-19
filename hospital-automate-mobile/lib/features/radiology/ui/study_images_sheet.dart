import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/app_scope.dart';
import '../../../core/localization/l10n.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/hms_button.dart';
import '../../../shared/widgets/hms_card.dart';
import '../../../shared/widgets/hms_dialog.dart';
import '../../../shared/widgets/states.dart';
import '../../../shared/widgets/tone.dart';
import '../../patient/ui/patient_ui.dart';
import '../data/imaging_repository.dart';
import 'radiology_forms.dart' show studyLine;

/// Web StudyImages (MF-005): a study's images, opened through the study's
/// audited endpoint, and "Attach image" for the technician or reporting
/// doctor while the study is open. The server checks type, size and role.
Future<void> showStudyImages(
  BuildContext context,
  ImagingStudy study, {
  required bool canUpload,
}) {
  final t = context.l10n;
  return showHmsModal<void>(
    context,
    title: t.imgImagesTitle,
    description: [studyLine(study), study.accession].join(' · '),
    body: StudyImagesPanel(study: study, canUpload: canUpload),
  );
}

/// "2.4 MB" or "35 KB" (web StudyImages size).
String fileSizeLabel(int bytes) => bytes >= 1048576
    ? '${(bytes / 1048576).toStringAsFixed(1)} MB'
    : '${(bytes / 1024).round().clamp(1, 1023)} KB';

class StudyImagesPanel extends StatefulWidget {
  const StudyImagesPanel({
    super.key,
    required this.study,
    required this.canUpload,
  });

  final ImagingStudy study;
  final bool canUpload;

  @override
  State<StudyImagesPanel> createState() => _StudyImagesPanelState();
}

class _StudyImagesPanelState extends State<StudyImagesPanel> {
  late final _services = AppScope.read(context);
  List<StudyImage>? _images;
  bool _uploading = false;
  int? _opening;
  String? _error;
  String? _notice;

  bool get _uploadAllowed =>
      widget.canUpload && imageOpenStatuses.contains(widget.study.status);

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final rows = await _services.imaging.images(widget.study.id);
      if (mounted) setState(() => _images = rows);
    } catch (error) {
      if (mounted) {
        setState(() {
          _images = const [];
          _error = apiErrorMessage(context.l10n, error);
        });
      }
    }
  }

  /// The server's own reason for a refused file (type, content, size,
  /// closed study), else the usual message.
  String _uploadError(AppLocalizations t, Object error) {
    if (error is ApiException) {
      final reason = (error.fieldErrors['file'] ?? error.fieldErrors['detail'])
          ?.join(' ');
      if (reason != null && reason.isNotEmpty) return reason;
    }
    return apiErrorMessage(t, error);
  }

  Future<void> _attach() async {
    final t = context.l10n;
    setState(() {
      _error = null;
      _notice = null;
    });
    final file = await _services.deviceFiles.pick(imageUploadExtensions);
    if (file == null || !mounted) return;
    if (!imageUploadExtensions.contains(file.extension)) {
      setState(() => _error = t.imgUploadWrongType);
      return;
    }
    if (file.size == 0 || file.size > maxImageUploadBytes) {
      setState(() => _error = t.imgUploadTooLarge);
      return;
    }
    setState(() => _uploading = true);
    try {
      await _services.imaging.uploadImage(
        widget.study.id,
        file.name,
        file.bytes,
      );
      if (!mounted) return;
      setState(() => _notice = t.imgUploaded(file.name));
      await _load();
    } catch (error) {
      if (mounted) setState(() => _error = _uploadError(t, error));
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  Future<void> _open(StudyImage image) async {
    final t = context.l10n;
    setState(() {
      _opening = image.id;
      _error = null;
    });
    try {
      final file = await _services.imaging.imageFile(widget.study.id, image.id);
      if (!mounted) return;
      if (file.isImage) {
        await showHmsModal<void>(
          context,
          title: image.title,
          body: InteractiveViewer(
            child: Image.memory(file.bytes, fit: BoxFit.contain),
          ),
        );
      } else if (file.isPdf) {
        await _services.deviceFiles.showPdf(image.title, file.bytes);
      } else {
        setState(() => _error = t.imgCannotShow);
      }
    } catch (error) {
      if (mounted) setState(() => _error = apiErrorMessage(t, error));
    } finally {
      if (mounted) setState(() => _opening = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final images = _images;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_error != null) ...[
          HmsAlert(tone: AlertTone.danger, title: _error!),
          const SizedBox(height: AppSpacing.x2),
        ],
        if (_notice != null) ...[
          HmsAlert(tone: AlertTone.success, title: _notice!),
          const SizedBox(height: AppSpacing.x2),
        ],
        if (images == null)
          const Center(child: CircularProgressIndicator())
        else if (images.isEmpty)
          HmsEmptyState(
            compact: true,
            icon: LucideIcons.imageUp,
            title: t.imgNoImages,
          )
        else
          HmsDividedColumn(
            children: [for (final image in images) _row(t, image)],
          ),
        const SizedBox(height: AppSpacing.x3),
        if (_uploadAllowed) ...[
          Align(
            alignment: Alignment.centerLeft,
            child: HmsButton(
              key: const Key('img-attach'),
              label: t.imgAttach,
              icon: LucideIcons.imageUp,
              variant: HmsButtonVariant.secondary,
              surface: HmsSurface.card,
              onPressed: _uploading ? null : _attach,
            ),
          ),
          const SizedBox(height: AppSpacing.x1),
          Text(t.imgAttachHint, style: AppTypography.caption()),
        ] else if (widget.canUpload)
          Text(t.imgClosedForImages, style: AppTypography.small()),
      ],
    );
  }

  Widget _row(AppLocalizations t, StudyImage image) => Padding(
    padding: AppSpacing.cardRow,
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                image.title,
                style: AppTypography.body(weight: FontWeight.w600),
              ),
              Text(
                [
                  if (image.fileSize != null) fileSizeLabel(image.fileSize!),
                  formatDateTime(t, image.uploadedAt),
                ].join(' · '),
                style: AppTypography.small(),
              ),
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.x2),
        HmsButton(
          key: Key('img-open-${image.id}'),
          label: t.imgOpen,
          size: HmsButtonSize.small,
          variant: HmsButtonVariant.secondary,
          surface: HmsSurface.card,
          onPressed: _opening == null ? () => _open(image) : null,
        ),
      ],
    ),
  );
}
