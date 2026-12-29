import 'dart:async';
import 'package:material_ui/material_ui.dart';
import '../models/farmasi_queue.dart';

enum QueueColumnVariant { nonRacikan, racikan }

class QueueCallColumn extends StatefulWidget {
  const QueueCallColumn({
    super.key,
    required this.variant,
    required this.icon,
    required this.callTitle,
    required this.listTitle,
    required this.currentNumber,
    required this.currentName,
    required this.items,
    required this.emptyText,
  });

  final QueueColumnVariant variant;
  final IconData icon;
  final String callTitle;
  final String listTitle;
  final String currentNumber;
  final String currentName;
  final List<FarmasiQueueItem> items;
  final String emptyText;

  @override
  State<QueueCallColumn> createState() => _QueueCallColumnState();
}

class _QueueCallColumnState extends State<QueueCallColumn> {
  final ScrollController _scrollController = ScrollController();
  Timer? _scrollTimer;
  double _direction = 1.0;

  @override
  void initState() {
    super.initState();
    _scrollTimer = Timer.periodic(const Duration(milliseconds: 60), (_) {
      if (!_scrollController.hasClients) return;
      final position = _scrollController.position;
      if (position.maxScrollExtent <= 0) {
        if (position.pixels != 0) _scrollController.jumpTo(0);
        return;
      }

      var next = position.pixels + _direction;
      if (next >= position.maxScrollExtent) {
        next = position.maxScrollExtent;
        _direction = -1.0;
      } else if (next <= 0) {
        next = 0;
        _direction = 1.0;
      }
      _scrollController.jumpTo(next);
    });
  }

  @override
  void dispose() {
    _scrollTimer?.cancel();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isNonRacikan = widget.variant == QueueColumnVariant.nonRacikan;

    final callHeaderColors = isNonRacikan
        ? const [Color(0xFF0284C7), Color(0xFF0369A1)]
        : const [Color(0xFFD97706), Color(0xFFB45309)];
    final listHeaderColor =
        isNonRacikan ? const Color(0xFF0369A1) : const Color(0xFFB45309);
    final badgeBg =
        isNonRacikan ? const Color(0xFFE0F2FE) : const Color(0xFFFEF3C7);
    final badgeFg =
        isNonRacikan ? const Color(0xFF0369A1) : const Color(0xFFB45309);

    return Column(
      children: [
        // Card Panggilan Saat Ini
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            boxShadow: const [
              BoxShadow(
                color: Colors.black26,
                blurRadius: 12,
                offset: Offset(0, 4),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: callHeaderColors),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(widget.icon, color: Colors.white, size: 20),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        widget.callTitle,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                child: Column(
                  children: [
                    Text(
                      widget.currentNumber.isEmpty ? '-' : widget.currentNumber,
                      style: const TextStyle(
                        color: Color(0xFF0F172A),
                        fontSize: 70,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 2,
                        height: 1.0,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      widget.currentName.isEmpty ? '-' : widget.currentName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Color(0xFF1E293B),
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        // Card Daftar Antrian
        Expanded(
          child: Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black26,
                  blurRadius: 12,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                Container(
                  width: double.infinity,
                  color: listHeaderColor,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.format_list_numbered,
                        color: Colors.white,
                        size: 18,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          widget.listTitle,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13.5,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.4,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          '${widget.items.length} Menunggu',
                          style: const TextStyle(
                            color: Color(0xFF0F172A),
                            fontSize: 11.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: widget.items.isEmpty
                      ? Center(
                          child: Text(
                            widget.emptyText,
                            style: const TextStyle(
                              color: Color(0xFF94A3B8),
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        )
                      : ListView.builder(
                          controller: _scrollController,
                          itemCount: widget.items.length,
                          itemBuilder: (context, index) {
                            final item = widget.items[index];
                            final rowColor = index.isOdd
                                ? const Color(0xFFF8FAFC)
                                : Colors.white;
                            return Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: rowColor,
                                border: const Border(
                                  bottom: BorderSide(
                                    color: Color(0xFFF1F5F9),
                                    width: 1,
                                  ),
                                ),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    constraints:
                                        const BoxConstraints(minWidth: 58),
                                    alignment: Alignment.center,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: badgeBg,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      item.nomor,
                                      style: TextStyle(
                                        color: badgeFg,
                                        fontSize: 16,
                                        fontWeight: FontWeight.w800,
                                        fontFeatures: const [
                                          FontFeature.tabularFigures(),
                                        ],
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      item.nama,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: Color(0xFF1E293B),
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
