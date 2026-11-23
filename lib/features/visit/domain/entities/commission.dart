/// The agent's share of a sale, as the server computes it: the price times
/// the rate, rounded to the dinar, halves rounded up. Shown live; the
/// server's figure on the receipt is the one that counts.
abstract final class Commission {
  static int of(int priceDzd, num ratePercent) {
    // In basis points (10 % → 1000, 7.5 % → 750), so the rounding is done on
    // integers and a half is never lost to floating point.
    final basisPoints = (ratePercent * 100).round();
    return (priceDzd * basisPoints + 5000) ~/ 10000;
  }
}
