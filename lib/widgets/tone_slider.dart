import 'package:flutter/material.dart';

class ToneSlider extends StatefulWidget {
  final List<Map<String, dynamic>> tones;
  final String selected;
  final bool enabled;
  final ValueChanged<String> onSelected;
  const ToneSlider({super.key, required this.tones, required this.selected,
    required this.enabled, required this.onSelected});
  @override
  State<ToneSlider> createState() => _ToneSliderState();
}
class _ToneSliderState extends State<ToneSlider> {
  int? _drag;
  static const emojis = {'natural':'✨','romantico':'💘','engraçado':'😂',
    'flertar':'❣️','misterioso':'🕵️','picante':'🔥','toxico':'🧊'};
  @override
  Widget build(BuildContext context) {
    final tones = widget.tones;
    if (tones.length < 2) return const SizedBox.shrink();
    final selected = tones.indexWhere((t) => t['key'] == widget.selected);
    final index = _drag ?? (selected < 0 ? 0 : selected);
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
      child: LayoutBuilder(builder: (context, c) {
        final cell = c.maxWidth / tones.length;
        final track = c.maxWidth - cell;
        int at(double x) => ((x - cell / 2) / track * (tones.length - 1)).round().clamp(0, tones.length - 1).toInt();
        void commit(int i) {
          setState(() => _drag = null);
          if (widget.enabled && i != selected) widget.onSelected(tones[i]['key'] as String);
        }
        return Semantics(
          slider: true,
          value: tones[index]['label'] as String,
          onIncrease: widget.enabled && index < tones.length - 1 ? () => commit(index + 1) : null,
          onDecrease: widget.enabled && index > 0 ? () => commit(index - 1) : null,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Row(children: List.generate(tones.length, (i) => Expanded(child: GestureDetector(
              onTap: widget.enabled ? () => commit(i) : null,
              child: SizedBox(height: 20, child: Center(child: FittedBox(fit: BoxFit.scaleDown,
                child: Text((tones[i]['label'] as String).split(' ').first,
                  style: TextStyle(fontSize: 10, fontWeight: i == index ? FontWeight.w800 : FontWeight.w500))))),
            )))),
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapUp: widget.enabled ? (d) => commit(at(d.localPosition.dx)) : null,
              onHorizontalDragStart: widget.enabled ? (d) => setState(() => _drag = at(d.localPosition.dx)) : null,
              onHorizontalDragUpdate: widget.enabled ? (d) => setState(() => _drag = at(d.localPosition.dx)) : null,
              onHorizontalDragEnd: widget.enabled ? (_) => commit(_drag ?? index) : null,
              onHorizontalDragCancel: () => setState(() => _drag = null),
              child: SizedBox(height: 38, child: Stack(alignment: Alignment.center, children: [
                Positioned(left: cell / 2, right: cell / 2, child: Container(height: 8,
                  decoration: BoxDecoration(borderRadius: BorderRadius.circular(20),
                    gradient: const LinearGradient(colors: [Color(0xFFFFB34D), Color(0xFFFF7659), Color(0xFFE93450)])))),
                Positioned(left: cell / 2 + track * index / (tones.length - 1) - 15,
                  child: Container(width: 30, height: 30, alignment: Alignment.center,
                    decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle,
                      boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 5, offset: Offset(0,2))]),
                    child: Text(emojis[tones[index]['key']] ?? '✨', style: const TextStyle(fontSize: 16)))),
              ])),
            ),
          ]),
        );
      }),
    );
  }
}
