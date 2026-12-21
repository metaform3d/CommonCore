import Testing
@testable import CommonCore

// Times are multiples of powers of two, so sums and remainders are exact and compare with ==.

/// records the time steps it is given, and lasts for `total`
private final class Probe: Animated {
    let val: AnimationInterval
    var steps: [Float] = []
    init(_ total: Float) { val = .init(total: total) }
    func update(dt: Float) {
        steps.append(dt)
        val.update(dt: dt)
    }
    var remainder: Float? { val.remainder }
}

@Suite struct AnimationIntervalTests {
    @Test func runsThenReportsRemainder() {
        let a = AnimationInterval(total: 2)
        #expect(!a.done)
        #expect(a.fraction == 0)
        a.update(dt: 0.5)
        #expect(a.remainder == nil)
        #expect(a.fraction == 0.25)
        a.update(dt: 2)
        #expect(a.done)
        #expect(a.remainder == 0.5)
    }

    @Test func exactEndIsDoneWithZeroRemainder() {
        let a = AnimationInterval(total: 1)
        a.update(dt: 0.5)
        #expect(!a.done)
        a.update(dt: 0.5)
        #expect(a.remainder == 0)
        #expect(a.fraction == 1)
    }

    @Test func zeroLengthFinishesOnFirstUpdate() {
        // not done before it is run, or gangs would drop it without updating it
        let a = AnimationInterval(total: 0)
        #expect(!a.done)
        a.update(dt: 0.5)
        #expect(a.remainder == 0.5)
        #expect(a.curve(.linear) == 1)

        let b = AnimationInterval(total: 0)
        b.update(dt: 0)
        #expect(b.remainder == 0)
        #expect(b.fraction == 1)
    }

    @Test func zeroStepDoesNotFinish() {
        let a = AnimationInterval(total: 1)
        a.update(dt: 0)
        #expect(!a.done)
    }

    @Test func curveUsesFractionAndClamps() {
        let a = AnimationInterval(total: 2)
        a.update(dt: 1)
        #expect(a.curve(.easeInQuad) == 0.25)
        a.update(dt: 3)
        #expect(a.curve(.easeInQuad) == 1)
    }
}

@Suite struct AnimationEventTests {
    @Test func firesOnceAndConsumesNoTime() {
        var count = 0
        let e = AnimationEvent { count += 1 }
        #expect(!e.done)
        #expect(count == 0)
        e.update(dt: 0.75)
        #expect(count == 1)
        #expect(e.remainder == 0.75)
    }
}

@Suite struct AnimationGangTests {
    @Test(arguments: [AnimationGangType.serial, .parallel])
    func emptyIsDone(type: AnimationGangType) {
        #expect(AnimationGang(type).remainder == 0)
        let finished = AnimationInterval(total: 1)
        finished.update(dt: 3)
        // time left over from before the gang existed is not the gang's
        #expect(AnimationGang(type, [finished]).remainder == 0)
    }

    @Test(arguments: [AnimationGangType.serial, .parallel])
    func singleChildPassesRemainderThrough(type: AnimationGangType) {
        let g = AnimationGang(type, [AnimationInterval(total: 1)])
        g.update(dt: 0.75)
        #expect(!g.done)
        g.update(dt: 0.75)
        #expect(g.remainder == 0.5)
    }

    @Test(arguments: [AnimationGangType.serial, .parallel])
    func updateAfterDoneChangesNothing(type: AnimationGangType) {
        let p = Probe(1)
        let g = AnimationGang(type, [p])
        g.update(dt: 1.5)
        g.update(dt: 1)
        #expect(g.remainder == 0.5)
        #expect(p.steps == [1.5])
    }

    // MARK: serial

    @Test func serialHandsRemainderToNext() {
        let a = Probe(1), b = Probe(2)
        let g = AnimationGang(.serial, [a, b])
        g.update(dt: 0.75)
        #expect(b.steps.isEmpty)
        g.update(dt: 0.75)
        #expect(a.steps == [0.75, 0.75])
        #expect(b.steps == [0.5])
        #expect(!g.done)
        g.update(dt: 1.75)
        #expect(g.remainder == 0.25)
    }

    @Test func serialFinishesManyInOneUpdate() {
        let a = Probe(1), b = Probe(0.5), c = Probe(2)
        let g = AnimationGang(.serial, [a, b, c])
        g.update(dt: 4)
        #expect(a.steps == [4])
        #expect(b.steps == [3])
        #expect(c.steps == [2.5])
        #expect(g.remainder == 0.5)
    }

    @Test func serialEventFiresWhenPreviousEndsExactly() {
        var fired = false
        let after = Probe(1)
        let g = AnimationGang(.serial, [AnimationInterval(total: 1), AnimationEvent { fired = true }, after])
        g.update(dt: 1)
        #expect(fired)
        #expect(after.steps == [0])
        #expect(!g.done)
        g.update(dt: 1)
        #expect(g.remainder == 0)
    }

    @Test func serialEventPassesTimeOn() {
        var log: [String] = []
        let after = Probe(1)
        let g = AnimationGang(.serial, [
            AnimationEvent { log.append("a") },
            AnimationInterval(total: 1),
            AnimationEvent { log.append("b") },
            after,
        ])
        g.update(dt: 0.5)
        #expect(log == ["a"])
        g.update(dt: 0.75)
        #expect(log == ["a", "b"])
        #expect(after.steps == [0.25])
    }

    // MARK: parallel

    @Test(arguments: [[1, 2, 3], [3, 2, 1], [2, 3, 1]] as [[Float]])
    func parallelRemainderIsFromLongestChild(totals: [Float]) {
        let g = AnimationGang(.parallel, totals.map { AnimationInterval(total: $0) })
        g.update(dt: 3.5)
        #expect(g.remainder == 0.5)
    }

    @Test func parallelIgnoresRemaindersOfEarlierUpdates() {
        let short = Probe(1), long = Probe(3)
        let g = AnimationGang(.parallel, [short, long])
        g.update(dt: 1.125)
        #expect(short.remainder == 0.125)
        #expect(!g.done)
        g.update(dt: 2.375)
        #expect(short.steps == [1.125])
        #expect(long.steps == [1.125, 2.375])
        #expect(g.remainder == 0.5)
    }

    @Test func parallelEventDoesNotInflateRemainder() {
        var count = 0
        let g = AnimationGang(.parallel, [AnimationEvent { count += 1 }, AnimationInterval(total: 1)])
        g.update(dt: 1.25)
        #expect(count == 1)
        #expect(g.remainder == 0.25)
    }

    // MARK: nesting

    @Test func serialContinuesFromEndOfParallel() {
        let after = Probe(1)
        let g = AnimationGang(.serial, [
            AnimationGang(.parallel, [AnimationInterval(total: 0.5), AnimationInterval(total: 2)]),
            after,
        ])
        g.update(dt: 2.25)
        #expect(after.steps == [0.25])
        g.update(dt: 1)
        #expect(g.remainder == 0.25)
    }

    @Test func parallelOfSerials() {
        let g = AnimationGang(.parallel, [
            AnimationGang(.serial, [AnimationInterval(total: 1), AnimationInterval(total: 1)]),
            AnimationGang(.serial, [AnimationInterval(total: 0.5), AnimationInterval(total: 2)]),
        ])
        g.update(dt: 3)
        #expect(g.remainder == 0.5)
    }

    @Test(arguments: [0.125, 0.25, 0.375, 0.5, 0.75, 1, 1.625, 3, 10] as [Float])
    func totalTimeDoesNotDependOnStep(dt: Float) {
        // 1 + max(0.5, 0.25 + 1.5) + 0.5 = 3.25
        let g = AnimationGang(.serial, [
            AnimationInterval(total: 1),
            AnimationGang(.parallel, [
                AnimationInterval(total: 0.5),
                AnimationGang(.serial, [
                    AnimationInterval(total: 0.25),
                    AnimationEvent {},
                    AnimationInterval(total: 1.5),
                ]),
            ]),
            AnimationInterval(total: 0.5),
        ])
        var elapsed: Float = 0
        while !g.done && elapsed < 100 {
            g.update(dt: dt)
            elapsed += dt
        }
        #expect(g.remainder == elapsed - 3.25)
        #expect(elapsed - dt < 3.25)  // done in the first update that reaches the end
    }

    // MARK: queries

    @Test func enumActiveVisitsRunningLeaves() {
        let a = Probe(1), b = Probe(2), c = Probe(1)
        let g = AnimationGang(.serial, [AnimationGang(.parallel, [a, b]), c])
        func active() -> [ObjectIdentifier] {
            var found: [ObjectIdentifier] = []
            g.enumActive { found.append(ObjectIdentifier($0)) }
            return found
        }
        #expect(active() == [ObjectIdentifier(a), ObjectIdentifier(b)])
        g.update(dt: 1.5)
        #expect(active() == [ObjectIdentifier(b)])
        g.update(dt: 1)
        #expect(active() == [ObjectIdentifier(c)])
        g.update(dt: 1)
        #expect(active().isEmpty)
    }

    @Test func queryActiveStopsAtFirstResult() {
        let a = Probe(1), b = Probe(2), c = Probe(3)
        let g = AnimationGang(.parallel, [a, b, c])
        var visited = 0
        let total = g.queryActive { anim -> Float? in
            visited += 1
            guard let p = anim as? Probe, p.val.total > 1 else { return nil }
            return p.val.total
        }
        #expect(total == 2)
        #expect(visited == 2)
    }
}

@Suite struct AnimationCurveTests {
    static let all: [AnimationCurve] = [
        .linear,
        .easeInQuad, .easeOutQuad, .easeInOutQuad,
        .easeInCubic, .easeOutCubic, .easeInOutCubic,
        .easeInQuart, .easeOutQuart, .easeInOutQuart,
        .easeInSine, .easeOutSine, .easeInOutSine,
        .easeInExpo, .easeOutExpo, .easeInOutExpo,
        .easeOutElastic, .easeOutBounce,
    ]

    @Test(arguments: all) func endpointsAndClamping(curve: AnimationCurve) {
        #expect(abs(curve.map(t: 0)) < 1e-6)
        #expect(abs(curve.map(t: 1) - 1) < 1e-6)
        #expect(curve.map(t: -1) == curve.map(t: 0))
        #expect(curve.map(t: 2) == curve.map(t: 1))
    }

    @Test(arguments: all) func continuous(curve: AnimationCurve) {
        // catches mismatched pieces; the steepest curve moves well under 0.05 per step
        let n = 1000
        for i in 0..<n {
            let a = curve.map(t: Float(i) / Float(n)), b = curve.map(t: Float(i + 1) / Float(n))
            #expect(abs(b - a) < 0.05)
        }
    }

    @Test(arguments: [.easeInOutQuad, .easeInOutCubic, .easeInOutQuart, .easeInOutSine, .easeInOutExpo] as [AnimationCurve])
    func inOutIsSymmetric(curve: AnimationCurve) {
        for t: Float in [0, 0.125, 0.25, 0.375, 0.5] {
            #expect(abs(curve.map(t: t) + curve.map(t: 1 - t) - 1) < 1e-5)
        }
    }

    @Test func mapWithMax() {
        #expect(AnimationCurve.easeInQuad.map(x: 2, max: 4) == 0.25)
    }
}
