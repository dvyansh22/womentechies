import 'package:flutter/material.dart';

import '../../data/models/incident_model.dart';

class EvidenceUploadWidget extends StatelessWidget {
  const EvidenceUploadWidget({
    required this.attachments,
    required this.onAdd,
    required this.onRemove,
    super.key,
  });

  final List<EvidenceAttachment> attachments;
  final ValueChanged<EvidenceAttachment> onAdd;
  final ValueChanged<EvidenceAttachment> onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Evidence', style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        Text(
          'Attach image, audio, or video evidence for the backend-ready report flow.',
          style: theme.textTheme.bodyMedium,
        ),
        const SizedBox(height: 14),
        FilledButton.icon(
          onPressed: () => _openPicker(context),
          icon: const Icon(Icons.add_a_photo_rounded),
          label: const Text('Add evidence'),
        ),
        const SizedBox(height: 14),
        if (attachments.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: theme.dividerColor),
            ),
            child: const Text('No evidence added yet.'),
          )
        else
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: attachments
                .map(
                  (attachment) => Chip(
                    label: Text(attachment.name),
                    avatar: Icon(_iconForType(attachment.type), size: 18),
                    onDeleted: () => onRemove(attachment),
                  ),
                )
                .toList(),
          ),
      ],
    );
  }

  Future<void> _openPicker(BuildContext context) async {
    final option = await showModalBottomSheet<String>(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.image_outlined),
                title: const Text('Add image'),
                onTap: () => Navigator.pop(context, 'image'),
              ),
              ListTile(
                leading: const Icon(Icons.mic_none_rounded),
                title: const Text('Add audio note'),
                onTap: () => Navigator.pop(context, 'audio'),
              ),
              ListTile(
                leading: const Icon(Icons.videocam_outlined),
                title: const Text('Add video clip'),
                onTap: () => Navigator.pop(context, 'video'),
              ),
            ],
          ),
        );
      },
    );

    if (option == null) {
      return;
    }

    final attachment = EvidenceAttachment(
      id: 'evidence-${DateTime.now().microsecondsSinceEpoch}',
      name: switch (option) {
        'audio' => 'audio_note.m4a',
        'video' => 'clip_${DateTime.now().second}.mp4',
        _ => 'image_${DateTime.now().second}.jpg',
      },
      type: option,
    );
    onAdd(attachment);
  }

  IconData _iconForType(String type) {
    switch (type) {
      case 'audio':
        return Icons.mic_none_rounded;
      case 'video':
        return Icons.videocam_outlined;
      default:
        return Icons.image_outlined;
    }
  }
}
