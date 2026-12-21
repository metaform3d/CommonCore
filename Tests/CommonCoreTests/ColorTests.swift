import CommonCore
import Testing

struct ColorTests {
    func approx(_ a: Double, _ b: Double) -> Bool { abs(a - b) < 1e-5 }
    func approx(_ a: Color, _ b: Color) -> Bool {
        approx(a.r, b.r) && approx(a.g, b.g) && approx(a.b, b.b) && approx(a.a, b.a)
    }

    @Test func hexIsRRGGBB() {
        let c = Color(hex: 0xFF8000, alpha: 0.5)
        #expect(c == Color(r: 1, g: 128.0 / 255, b: 0, a: 0.5))
    }

    @Test func opacityAndMixing() {
        #expect(Color.white.opacity(0.25).a == 0.25)
        #expect(approx(Color.black.mixed(with: .white, 0.5), Color(r: 0.5, g: 0.5, b: 0.5)))
    }

    @Test func colorRoundTripsThroughColorF() {
        let c = Color(r: 0.2, g: 0.4, b: 0.6, a: 0.8)
        #expect(approx(Color(ColorF(c)), c))
    }

    @Test func hsvColorFConvertsToRGB() {
        // Hue 1/3 is pure green.
        #expect(approx(Color(ColorF(hsv: 1.0 / 3, 1, 1, alpha: 0.5)), Color(r: 0, g: 1, b: 0, a: 0.5)))
        #expect(approx(Color(hue: 2.0 / 3, saturation: 1, value: 1), Color(r: 0, g: 0, b: 1)))
    }

    @Test func colorFArithmeticCarriesBack() {
        let darker = Color(ColorF(Color(r: 0.5, g: 0.5, b: 0.5)).deltaHSV(dVal: -0.25))
        #expect(approx(darker, Color(r: 0.25, g: 0.25, b: 0.25)))
    }
}
