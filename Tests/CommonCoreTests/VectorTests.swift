import CommonCore
import Testing

struct VectorTests {
    @Test func freeFunctionsMatchMethods() {
        let a: Vec3 = [1, 2, 3], b: Vec3 = [-2, 0.5, 4]
        #expect(dot(a, b) == a.dot(b))
        #expect(cross(a, b) == a.cross(b))
        #expect(length(a) == a.length)
        #expect(normalize(a) == a.normalized())
        let p: Vec2 = [3, 4], q: Vec2 = [-1, 2]
        #expect(dot(p, q) == p.dot(q))
        #expect(cross(p, q) == p.cross(q))
        #expect(length(p) == 5)
    }

    @Test func normalizedIsNilForZero() {
        #expect(Vec3.zero.normalized() == nil)
        #expect(Vec2.zero.normalized() == nil)
    }

    @Test func argmaxAndArgmin() {
        #expect(Vec3(3, 1, 2).argmax == 0 && Vec3(3, 1, 2).argmin == 1)
        #expect(Vec3(1, 1, 1).argmax == 2)
    }

    @Test func orthogonalAxesAreUnitAndPerpendicular() throws {
        // the Double tolerance is too tight for a result that went through Float
        try checkOrthogonalAxes(Float.self, tolerance: 1e-5)
        try checkOrthogonalAxes(Double.self, tolerance: 1e-14)
    }

    private func checkOrthogonalAxes<S: BinaryFloatingPoint & SIMDScalar>(_: S.Type, tolerance: S) throws {
        let vectors: [SIMD3<S>] = [.i, .j, .k, [1, 2, 3], [-3, 1 / 4, 4]]
        for v in vectors {
            let (a, b) = try #require(v.orthogonalAxes())
            #expect(abs(a.length - 1) < tolerance && abs(b.length - 1) < tolerance)
            #expect(abs(a.dot(v)) < tolerance && abs(b.dot(v)) < tolerance && abs(a.dot(b)) < tolerance)
        }
        #expect(SIMD3<S>().orthogonalAxes() == nil)
    }

    @Test func swizzle() {
        #expect(Vec4(1, 2, 3, 4).xyz == Vec3(1, 2, 3))
    }
}
