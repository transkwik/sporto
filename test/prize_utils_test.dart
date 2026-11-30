import 'package:flutter_test/flutter_test.dart';
import 'package:sporto/core/utils/prize_utils.dart';

void main() {
  test('credited prize requires wallet proof', () {
    expect(
      PrizeUtils.status({'status': 'CREDITED', 'is_wallet_credited': false}),
      PayoutStatus.needsReview,
    );
    expect(
      PrizeUtils.status({'status': 'CREDITED', 'is_wallet_credited': true}),
      PayoutStatus.credited,
    );
  });

  test('award without a payout has an award reference', () {
    expect(
      PrizeUtils.reference({'payout_id': null, 'award_id': 42}),
      'AWARD-42',
    );
  });
}
