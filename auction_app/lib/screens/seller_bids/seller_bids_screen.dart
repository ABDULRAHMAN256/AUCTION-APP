import 'package:flutter/material.dart';

import '../../models/auction.dart';
import '../../models/bid.dart';
import '../../services/auction_service.dart';
import '../../services/bid_history_service.dart';

class SellerBidsScreen extends StatefulWidget {
  const SellerBidsScreen({super.key});

  @override
  State<SellerBidsScreen> createState() => _SellerBidsScreenState();
}

class _SellerBidsScreenState extends State<SellerBidsScreen> {
  final AuctionService _auctionService = AuctionService();
  final BidHistoryService _bidHistoryService = BidHistoryService();

  bool _loading = true;
  String? _error;
  List<Map<String, dynamic>> _groups = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final listings = await _auctionService.getMyListings();
      final groups = <Map<String, dynamic>>[];

      for (final auction in listings) {
        final bids = await _bidHistoryService.getBidHistory(auction.assetId);
        groups.add({'auction': auction, 'bids': bids});
      }

      if (!mounted) return;
      setState(() {
        _groups = groups;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString().replaceFirst('Exception: ', '');
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Bids on My Listings')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Text(_error!))
              : _groups.isEmpty
                  ? const Center(child: Text('No listings yet.'))
                  : ListView(
                      padding: const EdgeInsets.all(16),
                      children: _groups.map((g) {
                        final auction = g['auction'] as Auction;
                        final bids = g['bids'] as List<Bid>;

                        return Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          child: ExpansionTile(
                            title: Text(auction.title),
                            subtitle: Text('${bids.length} bid(s)'),
                            children: bids.isEmpty
                                ? const [ListTile(title: Text('No bids yet'))]
                                : bids
                                    .map(
                                      (b) => ListTile(
                                        leading: const Icon(Icons.gavel),
                                        title: Text(
                                          'UGX ${b.bidAmount.toStringAsFixed(0)}',
                                        ),
                                        subtitle: Text('Bidder #${b.userId}'),
                                      ),
                                    )
                                    .toList(),
                          ),
                        );
                      }).toList(),
                    ),
    );
  }
}