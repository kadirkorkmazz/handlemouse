/// Turns fractional amounts into whole numbers without losing anything: what is not handed out
/// now is added to the next amount. Turning around drops the rest, so it never delays a reversal.
public struct WholeNumberCarry {
    private var isNegative = false
    /// Below zero when rounding up has handed out more than was received so far.
    private var rest = 0.0

    public init() {}

    public mutating func take(_ amount: Double, rounding: FloatingPointRoundingRule = .down) -> Int64 {
        if amount != 0, (amount < 0) != isNegative {
            isNegative.toggle()
            rest = 0
        }
        rest += abs(amount)
        // Without the tiny extra, 0.1 added ten times would stay just below 1.
        let whole = max(0, (rest + 1e-9).rounded(rounding))
        rest -= whole
        return Int64(isNegative ? -whole : whole)
    }
}
