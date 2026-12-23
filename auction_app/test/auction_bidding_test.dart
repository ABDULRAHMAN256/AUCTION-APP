import 'package:flutter_test/flutter_test.dart';
import 'package:auction_app/models/auction.dart';

Auction makeAuction({
  required String status,
  required DateTime startTime,
  required DateTime endTime,
}) {
  return Auction(
    assetId: 1,
    sellerId: 2,
    categoryId: 1,
    title: 'Test auction',
    startingPrice: 100,
    reservePrice: 100,
    minIncrement: 10,
    currentPrice: 100,
    status: status,
    startTime: startTime,
    endTime: endTime,
  );
}

void main() {
  test(
    'active auction remains live even when its start time is in the future',
    () {
      final now = DateTime.now();
      final auction = makeAuction(
        status: 'active',
        startTime: now.add(const Duration(hours: 1)),
        endTime: now.add(const Duration(hours: 2)),
      );

      expect(auction.displayStatus, 'live');
      expect(auction.isBiddingOpen, isTrue);
    },
  );

  test('bidding is closed for scheduled and ended auctions', () {
    final now = DateTime.now();
    final scheduledAuction = makeAuction(
      status: 'scheduled',
      startTime: now.add(const Duration(hours: 1)),
      endTime: now.add(const Duration(hours: 2)),
    );
    final endedAuction = makeAuction(
      status: 'active',
      startTime: now.subtract(const Duration(hours: 2)),
      endTime: now.subtract(const Duration(hours: 1)),
    );

    expect(scheduledAuction.isBiddingOpen, isFalse);
    expect(endedAuction.isBiddingOpen, isFalse);
  });

  test('scheduled auction can be bid on once its start time arrives', () {
    final now = DateTime.now();
    final auction = makeAuction(
      status: 'scheduled',
      startTime: now.subtract(const Duration(minutes: 1)),
      endTime: now.add(const Duration(hours: 1)),
    );

    expect(auction.displayStatus, 'live');
    expect(auction.isBiddingOpen, isTrue);
  });
}
