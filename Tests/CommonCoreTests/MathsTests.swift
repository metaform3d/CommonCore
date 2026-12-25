import CommonCore
import Testing

struct MathsTests {
    @Test func log10() {
        #expect(maths.log10(1000.0) == 3)
        #expect(maths.log10(Float(0.01)) == -2)
        #expect(maths.log10(1.0) == 0)
        #expect(abs(maths.log10(2.0) - 0.30102999566) < 1e-10)
    }
}
