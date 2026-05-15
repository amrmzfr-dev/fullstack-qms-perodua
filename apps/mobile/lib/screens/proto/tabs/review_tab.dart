import "package:flutter/material.dart";
import "package:perodua_qms_mobile/theme/proto_tokens.dart";
import "package:perodua_qms_mobile/widgets/proto_widgets.dart";

class ProtoReviewTab extends StatefulWidget {
  const ProtoReviewTab({super.key});

  @override
  State<ProtoReviewTab> createState() => _ProtoReviewTabState();
}

class _ProtoReviewTabState extends State<ProtoReviewTab> {
  int _stars = 4;
  int _waitMood = 2;
  final Set<String> _tags = <String>{"Friendly staff"};

  static const List<String> _allTags = <String>[
    "Clean facility",
    "Friendly staff",
    "Long wait",
    "Good communication",
    "Fast service",
  ];

  @override
  Widget build(BuildContext context) {
    final Brightness b = Theme.of(context).brightness;
    final Color bg = ProtoTokens.scaffoldBg(b);
    final Color surface = ProtoTokens.surface(b);
    final Color border = ProtoTokens.borderFor(b);

    return Scaffold(
      backgroundColor: bg,
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(22, 6, 22, 100),
          children: <Widget>[
            Text(
              "Your Feedback",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, letterSpacing: -0.8, color: ProtoTokens.textPrimary(b)),
            ),
            const SizedBox(height: 4),
            Text("Help us serve you better", style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: ProtoTokens.textMuted(b))),
            const SizedBox(height: 16),
            _FbCard(
              surface: surface,
              border: border,
              b: b,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text("Overall experience", style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: ProtoTokens.textPrimary(b))),
                  const SizedBox(height: 12),
                  Row(
                    children: <Widget>[
                      for (int i = 0; i < 5; i++) ...<Widget>[
                        if (i > 0) const SizedBox(width: 6),
                        Expanded(
                          child: AspectRatio(
                            aspectRatio: 1,
                            child: InkWell(
                              onTap: () => setState(() => _stars = i + 1),
                              borderRadius: BorderRadius.circular(12),
                              child: LayoutBuilder(
                                builder: (BuildContext context, BoxConstraints c) {
                                  final bool on = i < _stars;
                                  final double iconSize = (c.biggest.shortestSide * 0.52).clamp(22.0, 36.0);
                                  return DecoratedBox(
                                    decoration: BoxDecoration(
                                      color: on ? ProtoTokens.amberBg : ProtoTokens.bg3,
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(color: on ? ProtoTokens.amberBorder.withValues(alpha: 0.5) : ProtoTokens.fieldOutline(b)),
                                    ),
                                    child: Center(
                                      child: Icon(Icons.star_rounded, size: iconSize, color: on ? ProtoTokens.amber : ProtoTokens.textMuted(b)),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            _FbCard(
              surface: surface,
              border: border,
              b: b,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text("Waiting experience", style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: ProtoTokens.textPrimary(b))),
                  const SizedBox(height: 10),
                  Row(
                    children: <Widget>[
                      Expanded(child: _Emo(label: "Poor", emoji: "😠", selected: _waitMood == 0, onTap: () => setState(() => _waitMood = 0), b: b)),
                      const SizedBox(width: 6),
                      Expanded(child: _Emo(label: "Okay", emoji: "😐", selected: _waitMood == 1, onTap: () => setState(() => _waitMood = 1), b: b)),
                      const SizedBox(width: 6),
                      Expanded(child: _Emo(label: "Good", emoji: "😊", selected: _waitMood == 2, onTap: () => setState(() => _waitMood = 2), b: b)),
                      const SizedBox(width: 6),
                      Expanded(child: _Emo(label: "Great", emoji: "😄", selected: _waitMood == 3, onTap: () => setState(() => _waitMood = 3), b: b)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            _FbCard(
              surface: surface,
              border: border,
              b: b,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text("Leave a comment", style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: ProtoTokens.textPrimary(b))),
                  const SizedBox(height: 12),
                  TextField(
                    maxLines: 4,
                    style: TextStyle(fontSize: 12, color: ProtoTokens.textPrimary(b)),
                    decoration: InputDecoration(
                      hintText: "Share your thoughts...",
                      filled: true,
                      fillColor: ProtoTokens.bg3,
                      hintStyle: TextStyle(color: ProtoTokens.textMuted(b)),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: ProtoTokens.fieldOutline(b)),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: ProtoTokens.fieldOutline(b)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: ProtoTokens.greenBorder),
                      ),
                      contentPadding: const EdgeInsets.all(12),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: _allTags.map((String t) {
                final bool on = _tags.contains(t);
                return InkWell(
                  onTap: () => setState(() {
                    if (on) {
                      _tags.remove(t);
                    } else {
                      _tags.add(t);
                    }
                  }),
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: on ? ProtoTokens.greenBg : ProtoTokens.bg3,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: on ? ProtoTokens.greenBorder.withValues(alpha: 0.5) : ProtoTokens.fieldOutline(b)),
                    ),
                    child: Text(
                      t,
                      style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: on ? ProtoTokens.green : ProtoTokens.textSecondary(b)),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            ProtoPrimaryButton(
              label: "Submit Feedback",
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Thanks — feedback UI only for now.")));
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _FbCard extends StatelessWidget {
  const _FbCard({required this.child, required this.surface, required this.border, required this.b});

  final Widget child;
  final Color surface;
  final Color border;
  final Brightness b;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(ProtoTokens.r16),
        border: Border.all(color: ProtoTokens.borderFor(b)),
      ),
      child: child,
    );
  }
}

class _Emo extends StatelessWidget {
  const _Emo({
    required this.label,
    required this.emoji,
    required this.selected,
    required this.onTap,
    required this.b,
  });

  final String label;
  final String emoji;
  final bool selected;
  final VoidCallback onTap;
  final Brightness b;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
        decoration: BoxDecoration(
          color: selected ? ProtoTokens.greenBg : ProtoTokens.bg3,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: selected ? ProtoTokens.greenBorder.withValues(alpha: 0.5) : ProtoTokens.borderFor(b)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(emoji, style: const TextStyle(fontSize: 16, height: 1.1)),
            const SizedBox(height: 3),
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.w600,
                height: 1.1,
                color: selected ? ProtoTokens.green : ProtoTokens.textMuted(b),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
