import 'dart:io';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/day.dart';
import 'format.dart';
import 'scope.dart';
import 'themes.dart';
import 'widgets.dart';

/// Opens a form from the bottom. Once the year is closed only saved records
/// ([saved]) open, to be read.
Future<void> openForm(BuildContext context, Widget form, {bool saved = false}) async {
  if (!saved && !context.ensureOpen()) return;
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => form,
  );
}

class FormBody extends StatefulWidget {
  const FormBody({
    super.key,
    required this.title,
    required this.children,
    required this.onSave,
    this.onDelete,
  });

  final String title;
  final List<Widget> children;

  /// Saves and returns null, or returns what the user has to fix.
  final String? Function() onSave;
  final VoidCallback? onDelete;

  @override
  State<FormBody> createState() => _FormBodyState();
}

class _FormBodyState extends State<FormBody> {
  String? _error;

  void _save() {
    final error = widget.onSave();
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    context.snack(context.l.saved);
    Navigator.pop(context);
  }

  Future<void> _delete() async {
    final l = context.l;
    if (!await confirm(context, title: l.deleteTitle, body: l.deleteBody, action: l.delete)) return;
    if (!mounted) return;
    widget.onDelete!();
    context.snack(l.deleted);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(widget.title, style: context.text.headlineSmall),
              const SizedBox(height: 18),
              IgnorePointer(
                ignoring: context.store.readOnly,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [for (final c in widget.children) ...[c, const SizedBox(height: 16)]],
                ),
              ),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: Semantics(
                    liveRegion: true,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.error_outline, size: 20, color: Theme.of(context).colorScheme.error),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(_error!, style: context.text.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.error)),
                        ),
                      ],
                    ),
                  ),
                ),
              if (context.store.readOnly)
                Text(context.l.yearClosed, style: context.text.bodySmall)
              else
                FilledButton(onPressed: _save, child: Text(context.l.save)),
              if (widget.onDelete != null && !context.store.readOnly)
                TextButton(
                  onPressed: _delete,
                  style: TextButton.styleFrom(foregroundColor: Theme.of(context).colorScheme.error),
                  child: Text(context.l.delete),
                ),
            ],
          ),
        ),
      );
}

class TextInput extends StatelessWidget {
  const TextInput(
    this.controller, {
    super.key,
    required this.label,
    this.decimal = false,
    this.integer = false,
    this.lines = 1,
    this.helper,
  });

  final TextEditingController controller;
  final String label;
  final bool decimal;
  final bool integer;
  final int lines;
  final String? helper;

  @override
  Widget build(BuildContext context) => TextField(
        controller: controller,
        maxLines: lines,
        minLines: 1,
        textCapitalization: TextCapitalization.sentences,
        keyboardType: decimal
            ? const TextInputType.numberWithOptions(decimal: true)
            : integer
                ? TextInputType.number
                : null,
        inputFormatters: [
          if (decimal) FilteringTextInputFormatter.allow(RegExp('[0-9.,]')),
          if (integer) FilteringTextInputFormatter.digitsOnly,
        ],
        decoration: InputDecoration(labelText: label, helperText: helper),
      );
}

class DayField extends StatelessWidget {
  const DayField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.first = const Day(2027, 1, 1),
    this.last = const Day(2027, 12, 31),
  });

  final String label;
  final Day value;
  final ValueChanged<Day> onChanged;
  final Day first;
  final Day last;

  Future<void> _pick(BuildContext context) async {
    DateTime t(Day d) => DateTime(d.year, d.month, d.day);
    // Before 2027 starts, today is the only day that can be recorded.
    final begin = last.isBefore(first) ? last : first;
    final initial = value.isBefore(begin) ? begin : (value.isAfter(last) ? last : value);
    final picked = await showDatePicker(
      context: context,
      initialDate: t(initial),
      firstDate: t(begin),
      lastDate: t(last),
    );
    if (picked != null) onChanged(Day.fromDateTime(picked));
  }

  @override
  Widget build(BuildContext context) => InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => _pick(context),
        child: InputDecorator(
          decoration: InputDecoration(
            labelText: label,
            suffixIcon: const Icon(Icons.calendar_today_outlined, size: 20),
          ),
          child: Text(capital(fmtDayLong(value, context.lang)), style: context.text.bodyLarge),
        ),
      );
}

/// A 0 to [max] scale. With [emptyLabel] the answer may stay blank.
class ScoreField extends StatelessWidget {
  const ScoreField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.max = 10,
    this.divisions,
    this.emptyLabel,
  });

  final String label;
  final int? value;
  final ValueChanged<int?> onChanged;
  final int max;
  final int? divisions;
  final String? emptyLabel;

  @override
  Widget build(BuildContext context) {
    final shown = value == null ? emptyLabel! : (max == 100 ? '$value%' : context.l.outOfTen('$value'));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: Text(label, style: context.text.titleSmall)),
            const SizedBox(width: 8),
            Text(
              shown,
              style: value == null ? context.text.bodySmall : context.text.headlineSmall,
            ),
            if (emptyLabel != null && value != null)
              IconButton(
                tooltip: emptyLabel,
                onPressed: () => onChanged(null),
                icon: const Icon(Icons.close, size: 20),
              ),
          ],
        ),
        Slider(
          value: (value ?? 0).toDouble(),
          max: max.toDouble(),
          divisions: divisions ?? max,
          label: '${value ?? 0}',
          semanticFormatterCallback: (_) => '$label: $shown',
          onChanged: (v) => onChanged(v.round()),
        ),
      ],
    );
  }
}

class ChoiceField<T> extends StatelessWidget {
  const ChoiceField({
    super.key,
    required this.label,
    required this.options,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final Map<T, String> options;
  final T? value;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: context.text.titleSmall),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final o in options.entries)
                ChoiceChip(
                  label: Text(o.value),
                  selected: o.key == value,
                  onSelected: (_) => onChanged(o.key),
                ),
            ],
          ),
        ],
      );
}

/// Any number of [options] can be on at the same time.
class MultiChoiceField extends StatelessWidget {
  const MultiChoiceField({
    super.key,
    required this.label,
    required this.options,
    required this.values,
    required this.onToggle,
  });

  final String label;
  final Map<String, String> options;
  final Set<String> values;
  final ValueChanged<String> onToggle;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: context.text.titleSmall),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final o in options.entries)
                FilterChip(
                  label: Text(o.value),
                  selected: values.contains(o.key),
                  onSelected: (_) => onToggle(o.key),
                ),
            ],
          ),
        ],
      );
}

/// Takes, shows, replaces or removes one photo. [target] names the form, so a
/// photo survives if Android closes the app while the camera is open.
class PhotoField extends StatefulWidget {
  const PhotoField({
    super.key,
    required this.photo,
    required this.onChanged,
    required this.target,
    this.label,
    this.confirmRemoval = false,
  });

  final String? photo;
  final ValueChanged<String?> onChanged;
  final String target;
  final String? label;
  final bool confirmRemoval;

  @override
  State<PhotoField> createState() => _PhotoFieldState();
}

class _PhotoFieldState extends State<PhotoField> {
  bool _busy = false;

  Future<void> _pick(Future<File?> Function() from) async {
    if (!context.ensureOpen()) return;
    final photos = context.store.photos;
    final failed = context.l.photoFailed;
    setState(() => _busy = true);
    try {
      await photos.rememberTarget(widget.target);
      final file = await from();
      if (file != null) {
        final name = await photos.add(file);
        if (mounted) widget.onChanged(name);
      }
      await photos.takeTarget();
    } catch (_) {
      if (mounted) context.snack(failed);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _remove() async {
    final l = context.l;
    if (!context.ensureOpen()) return;
    if (widget.confirmRemoval &&
        !await confirm(context, title: l.removePhoto, body: l.deleteBody, action: l.delete)) {
      return;
    }
    if (mounted) widget.onChanged(null);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final source = context.photoSource;
    final photo = widget.photo;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.label != null) ...[
          Text(widget.label!, style: context.text.titleSmall),
          const SizedBox(height: 8),
        ],
        if (photo != null)
          Stack(
            children: [
              PhotoView(photo),
              if (!context.store.readOnly) Positioned(
                top: 8,
                right: 8,
                child: IconButton.filled(
                  tooltip: l.removePhoto,
                  onPressed: _remove,
                  icon: const Icon(Icons.delete_outline),
                ),
              ),
            ],
          )
        else if (_busy)
          const Padding(
            padding: EdgeInsets.all(12),
            child: Center(child: CircularProgressIndicator()),
          )
        else
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              OutlinedButton.icon(
                onPressed: () => _pick(source.camera),
                icon: const Icon(Icons.photo_camera_outlined),
                label: Text(l.takePhoto),
              ),
              OutlinedButton.icon(
                onPressed: () => _pick(source.gallery),
                icon: const Icon(Icons.photo_library_outlined),
                label: Text(l.fromGallery),
              ),
            ],
          ),
      ],
    );
  }
}

class PhotoView extends StatelessWidget {
  const PhotoView(this.name, {super.key, this.height = 220, this.width, this.radius = 14});

  final String name;
  final double height;
  final double? width;
  final double radius;

  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: Image.file(
          context.store.photos.file(name),
          height: height,
          width: width ?? double.infinity,
          fit: BoxFit.cover,
          cacheWidth: 1000,
          semanticLabel: context.l.photo,
          errorBuilder: (_, _, _) => Container(
            height: height,
            width: width ?? double.infinity,
            color: context.colors.lane,
            child: Icon(Icons.image_not_supported_outlined, color: context.colors.muted),
          ),
        ),
      );
}
