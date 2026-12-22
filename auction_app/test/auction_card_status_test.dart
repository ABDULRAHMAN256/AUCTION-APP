import 'package:auction_app/models/auction.dart';
import 'package:auction_app/widgets/auction_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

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

Future<void> pumpCard(WidgetTester tester, Auction auction) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: AuctionCard(auction: auction, onTap: () {}),
      ),
    ),
  );
}

void main() {
  testWidgets('active auction card displays live status', (tester) async {
    final now = DateTime.now();
    await pumpCard(
      tester,
      makeAuction(
        status: 'active',
        startTime: now.subtract(const Duration(hours: 1)),
        endTime: now.add(const Duration(hours: 1)),
      ),
    );

    expect(find.text('LIVE'), findsOneWidget);
    expect(find.textContaining('remaining'), findsOneWidget);
    expect(find.text('Auction closed'), findsNothing);
  });

  testWidgets('scheduled auction card displays upcoming status', (
    tester,
  ) async {
    final now = DateTime.now();
    await pumpCard(
      tester,
      makeAuction(
        status: 'scheduled',
        startTime: now.add(const Duration(hours: 1)),
        endTime: now.add(const Duration(hours: 2)),
      ),
    );

    expect(find.text('UPCOMING'), findsOneWidget);
    expect(find.textContaining('Starts '), findsOneWidget);
  });

  testWidgets('closed auction card displays ended status', (tester) async {
    final now = DateTime.now();
    await pumpCard(
      tester,
      makeAuction(
        status: 'closed',
        startTime: now.subtract(const Duration(hours: 2)),
        endTime: now.subtract(const Duration(hours: 1)),
      ),
    );

    expect(find.text('ENDED'), findsOneWidget);
    expect(find.text('Auction ended'), findsOneWidget);
  });
}
