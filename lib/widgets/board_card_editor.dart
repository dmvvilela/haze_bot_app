import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../i18n/strings.g.dart';
import '../models/board_card.dart';
import '../models/board_word.dart';
import '../services/board_card_store.dart';
import '../services/board_photo.dart';
import 'board_picture.dart';

/// The gallery and editor only run after an explicit add or edit action.
/// The board owns the one open store and refreshes after a successful save.
class BoardCardEditor extends StatefulWidget {
  const BoardCardEditor({
    super.key,
    required this.store,
    required this.language,
    this.index,
    this.pickPhoto = pickBoardPhoto,
  });

  final BoardCardStore store;
  final String language;
  final int? index;
  final Future<Uint8List?> Function() pickPhoto;

  @override
  State<BoardCardEditor> createState() => _BoardCardEditorState();
}

class _BoardCardEditorState extends State<BoardCardEditor> {
  final _form = GlobalKey<FormState>();
  final _labelFocus = FocusNode();
  late final _original = widget.index == null
      ? null
      : widget.store.cards[widget.index!];
  late final _label = TextEditingController(text: _original?.label);
  late final _phrase = TextEditingController(
    text: _original?.phrase == _original?.label ? null : _original?.phrase,
  );
  late BoardWord _picture = _original?.picture ?? BoardWord.together;
  late CardResponse _response = _original?.response ?? CardResponse.caring;
  late int _position = widget.index ?? widget.store.cards.length;
  late bool _usePhoto = _original?.photo != null;
  Uint8List? _newPhoto;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _labelFocus.dispose();
    _label.dispose();
    _phrase.dispose();
    super.dispose();
  }

  Future<void> _choosePhoto() async {
    FocusScope.of(context).unfocus();
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final data = await widget.pickPhoto();
      if (mounted && data != null) {
        _newPhoto = data;
        _usePhoto = true;
      }
    } catch (_) {
      _error = t.cards.photoError;
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _choosePicture() async {
    FocusScope.of(context).unfocus();
    final selected = await showModalBottomSheet<BoardWord>(
      context: context,
      showDragHandle: true,
      useSafeArea: true,
      isScrollControlled: true,
      builder: (context) => _Pictures(language: widget.language),
    );
    if (selected == null || !mounted) return;
    setState(() {
      _picture = selected;
      _usePhoto = false;
      _newPhoto = null;
      _error = null;
    });
  }

  Future<void> _delete() async {
    FocusScope.of(context).unfocus();
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: Text(t.cards.confirm(name: _original!.label)),
        content: Text(t.cards.detail),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(t.cards.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: Text(t.cards.delete),
          ),
        ],
      ),
    );
    if (mounted && confirm == true) await _commit(delete: true);
  }

  Future<void> _commit({bool delete = false}) async {
    if (_busy) return;
    if (!delete && !_form.currentState!.validate()) {
      _labelFocus.requestFocus();
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      if (delete) {
        await widget.store.delete(widget.index!);
      } else {
        final label = _label.text.trim();
        final phrase = _phrase.text.trim();
        await widget.store.save(
          BoardCard(
            label: label,
            phrase: phrase.isEmpty ? label : phrase,
            picture: _picture,
            response: _response,
            photo: _usePhoto ? _original?.photo : null,
          ),
          editing: widget.index,
          position: _position,
          newPhoto: _newPhoto,
        );
      }
      if (mounted) {
        Navigator.pop(context, delete ? null : widget.store.cards[_position]);
      }
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = t.cards.writeError;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final copy = t.cards;
    final total = widget.store.cards.length + (_original == null ? 1 : 0);
    final bigText = MediaQuery.textScalerOf(context).scale(15) > 19;
    final ImageProvider? image = _newPhoto != null
        ? MemoryImage(_newPhoto!)
        : _usePhoto
        ? FileImage(_original!.photo!)
        : null;
    final art = DecoratedBox(
      decoration: BoxDecoration(
        color: Color.alphaBlend(
          _picture.tint.withValues(alpha: .12),
          colors.surface,
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: _picture.tint.withValues(alpha: .35)),
      ),
      child: Padding(
        padding: EdgeInsets.all(image == null ? 12 : 4),
        child: CardArt(
          picture: _picture,
          photo: image,
          size: image == null ? 84 : 100,
        ),
      ),
    );
    final options = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FilledButton.tonalIcon(
          onPressed: _choosePhoto,
          icon: const Icon(Icons.add_photo_alternate_outlined),
          label: Text(_usePhoto ? copy.replace : copy.photo),
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: _choosePicture,
          icon: const Icon(Icons.interests_outlined),
          label: Text(copy.picture),
        ),
      ],
    );
    return PopScope(
      canPop: !_busy,
      child: Scaffold(
        appBar: AppBar(
          title: Text(_original == null ? copy.add : copy.edit),
          centerTitle: true,
        ),
        body: SafeArea(
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 540),
              child: AbsorbPointer(
                absorbing: _busy,
                child: Form(
                  key: _form,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (bigText ||
                            MediaQuery.sizeOf(context).width < 360) ...[
                          Center(child: art),
                          const SizedBox(height: 12),
                          options,
                        ] else
                          Row(
                            children: [
                              art,
                              const SizedBox(width: 16),
                              Expanded(child: options),
                            ],
                          ),
                        const SizedBox(height: 24),
                        TextFormField(
                          controller: _label,
                          focusNode: _labelFocus,
                          autocorrect: false,
                          enableIMEPersonalizedLearning: false,
                          textCapitalization: TextCapitalization.sentences,
                          textInputAction: TextInputAction.next,
                          maxLength: 24,
                          decoration: InputDecoration(
                            labelText: copy.label,
                            hintText: copy.labelHint,
                          ),
                          validator: (value) =>
                              value == null || value.trim().isEmpty
                              ? copy.requiredLabel
                              : null,
                          autovalidateMode: AutovalidateMode.onUserInteraction,
                        ),
                        const SizedBox(height: 10),
                        TextFormField(
                          controller: _phrase,
                          autocorrect: false,
                          enableIMEPersonalizedLearning: false,
                          textCapitalization: TextCapitalization.sentences,
                          textInputAction: TextInputAction.done,
                          minLines: 1,
                          maxLines: 3,
                          maxLength: 120,
                          decoration: InputDecoration(
                            labelText: copy.phrase,
                            hintText: copy.phraseHint,
                            helperText: copy.phraseHelp,
                            helperMaxLines: 3,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          copy.response,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 10),
                        _Responses(
                          value: _response,
                          onSelect: (value) =>
                              setState(() => _response = value),
                        ),
                        if (total > 1) ...[
                          const SizedBox(height: 20),
                          DropdownButtonFormField<int>(
                            initialValue: _position,
                            isExpanded: true,
                            decoration: InputDecoration(
                              labelText: copy.position,
                              prefixIcon: const Icon(Icons.swap_vert_rounded),
                            ),
                            items: [
                              for (var i = 0; i < total; i++)
                                DropdownMenuItem(
                                  value: i,
                                  child: Text('${i + 1}'),
                                ),
                            ],
                            onChanged: (value) =>
                                setState(() => _position = value!),
                          ),
                        ],
                        const SizedBox(height: 20),
                        Text(
                          copy.local,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: colors.onSurfaceVariant,
                            fontSize: 13,
                          ),
                        ),
                        if (_original != null)
                          TextButton.icon(
                            onPressed: _delete,
                            style: TextButton.styleFrom(
                              foregroundColor: colors.error,
                            ),
                            icon: const Icon(Icons.delete_outline_rounded),
                            label: Text(copy.delete),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        bottomNavigationBar: SafeArea(
          top: false,
          child: Align(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 540),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (_error != null)
                      Semantics(
                        liveRegion: true,
                        child: Text(
                          _error!,
                          style: TextStyle(color: colors.error),
                        ),
                      ),
                    FilledButton.icon(
                      onPressed: _busy ? null : _commit,
                      icon: const Icon(Icons.check_rounded),
                      label: Text(copy.save),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Responses extends StatelessWidget {
  const _Responses({required this.value, required this.onSelect});
  final CardResponse value;
  final ValueChanged<CardResponse> onSelect;

  @override
  Widget build(BuildContext context) {
    final copy = t.cards;
    final colors = Theme.of(context).colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (response, label, picture) in [
          (CardResponse.caring, copy.caring, BoardWord.hug),
          (CardResponse.happy, copy.happy, BoardWord.happy),
          (CardResponse.quiet, copy.quiet, BoardWord.sleepy),
        ])
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: Semantics(
                selected: response == value,
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: colors.onSurface,
                    backgroundColor: response == value
                        ? Color.alphaBlend(
                            colors.primary.withValues(alpha: .13),
                            colors.surface,
                          )
                        : colors.surface,
                    side: response == value
                        ? BorderSide(color: colors.primary, width: 2)
                        : null,
                    padding: const EdgeInsets.symmetric(
                      vertical: 10,
                      horizontal: 2,
                    ),
                  ),
                  onPressed: () => onSelect(response),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CardArt(picture: picture, size: 38),
                      Text(label, textAlign: TextAlign.center),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _Pictures extends StatelessWidget {
  const _Pictures({required this.language});
  final String language;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * .72,
        ),
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 24),
          children: [
            Text(
              t.cards.picture,
              style: Theme.of(context).textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 18),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: [
                for (final word in BoardWord.values.where(
                  (w) => w.group != BoardGroup.core,
                ))
                  IconButton(
                    style: IconButton.styleFrom(
                      backgroundColor: Color.alphaBlend(
                        word.tint.withValues(alpha: .1),
                        colors.surface,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                      padding: const EdgeInsets.all(10),
                    ),
                    tooltip: word.text(language).label,
                    onPressed: () => Navigator.pop(context, word),
                    icon: CardArt(picture: word, size: 54),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Both the editor and the board show the same crop. A missing or unreadable
/// image still leaves a working, labeled card with its chosen illustration.
class CardArt extends StatelessWidget {
  const CardArt({
    super.key,
    required this.picture,
    required this.size,
    this.photo,
  });
  final BoardWord picture;
  final double size;
  final ImageProvider? photo;

  @override
  Widget build(BuildContext context) {
    final fallback = CustomPaint(
      painter: BoardPicture(
        picture,
        light: Theme.of(context).brightness == Brightness.light,
      ),
      size: Size.square(size),
    );
    if (photo == null) return fallback;
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Image(
        image: photo!,
        width: size,
        height: size,
        fit: BoxFit.cover,
        excludeFromSemantics: true,
        errorBuilder: (_, _, _) => fallback,
      ),
    );
  }
}
