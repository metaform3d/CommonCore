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
        for v: Vec3 in [.i, .j, .k, [1, 2, 3], [-3, 0.25, 4]] {
            let (a, b) = try #require(v.orthogonalAxes())
            #expect(abs(a.length - 1) < 1e-5 && abs(b.length - 1) < 1e-5)
            #expect(abs(a.dot(v)) < 1e-5 && abs(b.dot(v)) < 1e-5 && abs(a.dot(b)) < 1e-5)
        }
        #expect(Vec3.zero.orthogonalAxes() == nil)
    }

    @Test func swizzle() {
        #expect(Vec4(1, 2, 3, 4).xyz == Vec3(1, 2, 3))
    }
}
