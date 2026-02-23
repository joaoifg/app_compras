import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class PriceVoteButtons extends StatefulWidget {
  final String priceId;
  final int confirmedCount;
  final int rejectedCount;
  final Future<void> Function(String priceId) onConfirm;
  final Future<void> Function(String priceId) onReject;

  const PriceVoteButtons({
    super.key,
    required this.priceId,
    required this.confirmedCount,
    required this.rejectedCount,
    required this.onConfirm,
    required this.onReject,
  });

  @override
  State<PriceVoteButtons> createState() => _PriceVoteButtonsState();
}

class _PriceVoteButtonsState extends State<PriceVoteButtons> {
  late int _confirmedCount;
  late int _rejectedCount;
  bool _hasVoted = false;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _confirmedCount = widget.confirmedCount;
    _rejectedCount = widget.rejectedCount;
  }

  Future<void> _handleConfirm() async {
    if (_hasVoted || _loading) return;
    setState(() => _loading = true);
    try {
      await widget.onConfirm(widget.priceId);
      if (mounted) {
        setState(() {
          _confirmedCount++;
          _hasVoted = true;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(_parseError(e))),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _handleReject() async {
    if (_hasVoted || _loading) return;
    setState(() => _loading = true);
    try {
      await widget.onReject(widget.priceId);
      if (mounted) {
        setState(() {
          _rejectedCount++;
          _hasVoted = true;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(_parseError(e))),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  String _parseError(dynamic e) {
    final msg = e.toString();
    if (msg.contains('403')) return 'Voce nao pode votar no proprio preco';
    if (msg.contains('409')) return 'Voce ja votou neste preco';
    return 'Erro ao votar';
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Confirm button
        InkWell(
          onTap: _hasVoted || _loading ? null : _handleConfirm,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: _hasVoted
                  ? Colors.grey.withOpacity(0.1)
                  : Colors.green.withOpacity(0.1),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.thumb_up_outlined,
                  size: 16,
                  color: _hasVoted ? Colors.grey : Colors.green,
                ),
                const SizedBox(width: 4),
                Text(
                  '$_confirmedCount',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: _hasVoted ? Colors.grey : Colors.green,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 8),
        // Reject button
        InkWell(
          onTap: _hasVoted || _loading ? null : _handleReject,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: _hasVoted
                  ? Colors.grey.withOpacity(0.1)
                  : Colors.red.withOpacity(0.1),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.thumb_down_outlined,
                  size: 16,
                  color: _hasVoted ? Colors.grey : Colors.red,
                ),
                const SizedBox(width: 4),
                Text(
                  '$_rejectedCount',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: _hasVoted ? Colors.grey : Colors.red,
                  ),
                ),
              ],
            ),
          ),
        ),
        if (_loading)
          const Padding(
            padding: EdgeInsets.only(left: 8),
            child: SizedBox(
              width: 14,
              height: 14,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          ),
      ],
    );
  }
}
