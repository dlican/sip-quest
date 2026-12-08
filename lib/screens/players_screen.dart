import 'package:flutter/material.dart';

import '../app_state.dart';
import '../theme/palette.dart';
import '../widgets/pixel_ui.dart';
import '../l10n/l10n.dart';

class PlayersScreen extends StatefulWidget {
  const PlayersScreen({super.key, this.reason});
  final String? reason;

  @override
  State<PlayersScreen> createState() => _PlayersScreenState();
}

class _PlayersScreenState extends State<PlayersScreen> {
  final _ctrl = TextEditingController();
  final _focus = FocusNode();

  void _add() {
    if (context.app.addPlayer(_ctrl.text)) _ctrl.clear();
    _focus.requestFocus();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final pal = app.palette;
    return PixelScaffold(
      title: 'Names',
      body: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            sliver: SliverList.list(
              children: [
                if (widget.reason != null) ...[
                  PixelBox(
                    borderColor: pal.accent,
                    child: Text(widget.reason!, style: PixelFonts.body(pal.accent)),
                  ),
                  const SizedBox(height: 16),
                ],
                PixelBox(
                  padding: const EdgeInsets.fromLTRB(12, 4, 4, 4),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _ctrl,
                          focusNode: _focus,
                          autofocus: false,
                          textCapitalization: TextCapitalization.words,
                          style: PixelFonts.body(pal.text, size: 28),
                          cursorColor: pal.accent,
                          decoration: InputDecoration(
                            border: InputBorder.none,
                            hintText: tr(context, 'Player name'),
                            hintStyle: PixelFonts.body(pal.textDim, size: 28),
                          ),
                          onSubmitted: (_) => _add(),
                        ),
                      ),
                      PixelButton(label: '+', onTap: _add, size: 16),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                if (app.players.isEmpty)
                  Text(
                    tr(context, 'Optional. Every game works without names.\nAdd them and the phone will call whose turn it is.'),
                    textAlign: TextAlign.center,
                    style: PixelFonts.body(pal.textDim),
                  )
                else if (app.players.length > 1)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Text(
                      tr(context, 'Drag the handles to match where everyone sits. Turns go in this order.'),
                      style: PixelFonts.body(pal.textDim, size: 22),
                    ),
                  ),
              ],
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverReorderableList(
              itemCount: app.players.length,
              onReorderItem: app.movePlayer,
              proxyDecorator: (child, _, _) => Material(type: MaterialType.transparency, child: child),
              itemBuilder: (context, i) => Padding(
                key: ValueKey(app.players[i]),
                padding: const EdgeInsets.only(bottom: 10),
                child: _PlayerRow(index: i, name: app.players[i], onRemove: () => app.removePlayer(app.players[i])),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            sliver: SliverToBoxAdapter(
              child: PixelButton(
                label: 'Done',
                expand: true,
                onTap: () => Navigator.of(context).maybePop(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PlayerRow extends StatelessWidget {
  const _PlayerRow({required this.index, required this.name, required this.onRemove});
  final int index;
  final String name;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final pal = context.pal;
    return PixelBox(
      padding: const EdgeInsets.fromLTRB(4, 4, 14, 4),
      child: Row(
        children: [
          ReorderableDragStartListener(
            index: index,
            child: Semantics(
              label: tr(context, 'Drag to move {name}', {'name': name}),
              child: Padding(
                key: Key('drag-$name'),
                padding: const EdgeInsets.all(10),
                child: Icon(Icons.drag_handle, color: pal.textDim, size: 24),
              ),
            ),
          ),
          Text('P${index + 1}', style: PixelFonts.title(pal.secondary, size: 11)),
          const SizedBox(width: 14),
          Expanded(child: Text(name, style: PixelFonts.body(pal.text, size: 28))),
          GestureDetector(
            onTap: onRemove,
            child: Padding(
              padding: const EdgeInsets.all(6),
              child: Text('X', style: PixelFonts.title(pal.primary, size: 14)),
            ),
          ),
        ],
      ),
    );
  }
}
