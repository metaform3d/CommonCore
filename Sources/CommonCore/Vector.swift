// Vectors are the standard library's SIMD types. This file adds the usual geometry on top,
// in two styles that can be mixed freely:
// - methods, for any floating-point scalar: `a.dot(b)`, `v.length`, `v.normalized()`
// - free functions on the Float aliases: `dot(a, b)`, `length(v)`, `normalize(v)`
//
// `normalized()` returns nil for a (near) zero vector; `normalize(_:)` just divides.

public typealias Vec2 = SIMD2<Float>
public typealias Vec3 = SIMD3<Float>
public typealias Vec4 = SIMD4<Float>

// MARK: - Free functions

@inlinable public func dot(_ a: Vec2, _ b: Vec2) -> Float { (a * b).sum() }
@inlinable public func dot(_ a: Vec3, _ b: Vec3) -> Float { (a * b).sum() }

/// The z component of the 3D cross product: positive when `b` is counterclockwise from `a`
/// (with y up).
@inlinable public func cross(_ a: Vec2, _ b: Vec2) -> Float { a.x * b.y - a.y * b.x }
@inlinable public func cross(_ a: Vec3, _ b: Vec3) -> Vec3 {
    Vec3(a.y * b.z - a.z * b.y, a.z * b.x - a.x * b.z, a.x * b.y - a.y * b.x)
}

@inlinable public func length(_ v: Vec2) -> Float { dot(v, v).squareRoot() }
@inlinable public func length(_ v: Vec3) -> Float { dot(v, v).squareRoot() }

@inlinable public func normalize(_ v: Vec2) -> Vec2 { v / length(v) }
@inlinable public func normalize(_ v: Vec3) -> Vec3 { v / length(v) }

// MARK: - SIMD2

/// The zero vector for any scalar, also in generic code where the standard library's
/// `zero` (numeric scalars only) isn't available.
public extension SIMD2 {
    static var zero: Self { Self() }
}

public extension SIMD3 {
    static var zero: Self { Self() }
}

public extension SIMD2 where Scalar: BinaryFloatingPoint {
    static var i: Self { [1, 0] }
    static var j: Self { [0, 1] }

    var lengthSquared: Scalar {
        x * x + y * y
    }

    var length: Scalar {
        lengthSquared.squareRoot()
    }

    var to3D: SIMD3<Scalar> {
        [x, y, 0]
    }

    var transposed: Self { [y, x] }
    var counterclockwise90: Self { [-y, x] }
    var clockwise90: Self { [y, -x] }
    var invertingX: Self { [-x, y] }
    var invertingY: Self { [x, -y] }

    func lerp(to: Self, _ t: Scalar) -> Self {
        [x + (to.x - x) * t, y + (to.y - y) * t]
    }

    /// The unit vector in the same direction, or nil for a (near) zero vector.
    func normalized() -> Self? {
        let len = length
        if len > 1e-19 {
            return self / len
        }
        return nil
    }

    func dot(_ rhs: Self) -> Scalar {
        x * rhs.x + y * rhs.y
    }

    /// The z component of the 3D cross product.
    func cross(_ rhs: Self) -> Scalar {
        x * rhs.y - y * rhs.x
    }

    func elementwiseMin(_ rhs: Self) -> Self {
        Self(Swift.min(x, rhs.x), Swift.min(y, rhs.y))
    }

    func elementwiseMax(_ rhs: Self) -> Self {
        Self(Swift.max(x, rhs.x), Swift.max(y, rhs.y))
    }

    func quantize(at scale: Scalar) -> SIMD2<Int> {
        let scaled = self / scale
        return [Int(scaled.x.rounded()), Int(scaled.y.rounded())]
    }

    init(quantized: SIMD2<Int>, at scale: Scalar) {
        self = [Scalar(quantized.x) * scale, Scalar(quantized.y) * scale]
    }
}

// MARK: - SIMD3

public extension SIMD3 where Scalar: BinaryFloatingPoint {
    init(uniform x: Scalar) {
        self = [x, x, x]
    }

    static var i: Self { [1, 0, 0] }
    static var j: Self { [0, 1, 0] }
    static var k: Self { [0, 0, 1] }

    var xy: SIMD2<Scalar> {
        .init(x: x, y: y)
    }

    var lengthSquared: Scalar {
        x * x + y * y + z * z
    }

    var length: Scalar {
        lengthSquared.squareRoot()
    }

    var absoluteValue: Self {
        [abs(x), abs(y), abs(z)]
    }

    var invertingX: Self { .init(x: -x, y: y, z: z) }
    var invertingY: Self { .init(x: x, y: -y, z: z) }
    var invertingZ: Self { .init(x: x, y: y, z: -z) }

    func lerp(to: Self, _ t: Scalar) -> Self {
        [x + (to.x - x) * t, y + (to.y - y) * t, z + (to.z - z) * t]
    }

    /// The unit vector in the same direction, or nil for a (near) zero vector.
    func normalized() -> Self? {
        let len = length
        if len > 1e-19 {
            return self / len
        }
        return nil
    }

    func dot(_ rhs: Self) -> Scalar {
        x * rhs.x + y * rhs.y + z * rhs.z
    }

    func cross(_ rhs: Self) -> Self {
        [y * rhs.z - z * rhs.y, z * rhs.x - x * rhs.z, x * rhs.y - y * rhs.x]
    }

    func elementwiseMin(_ rhs: Self) -> Self {
        Self(Swift.min(x, rhs.x), Swift.min(y, rhs.y), Swift.min(z, rhs.z))
    }

    func elementwiseMax(_ rhs: Self) -> Self {
        Self(Swift.max(x, rhs.x), Swift.max(y, rhs.y), Swift.max(z, rhs.z))
    }

    /// Index (0...2) of the largest component; the later one on a tie.
    var argmax: Int {
        x > y ? (x > z ? 0 : 2) : (y > z ? 1 : 2)
    }

    /// Index (0...2) of the smallest component; the later one on a tie.
    var argmin: Int {
        x < y ? (x < z ? 0 : 2) : (y < z ? 1 : 2)
    }

    var maxReduce: Scalar {
        Swift.max(x, y, z)
    }

    var minReduce: Scalar {
        Swift.min(x, y, z)
    }

    func quantize(at scale: Scalar) -> SIMD3<Int> {
        let scaled = self / scale
        return [Int(scaled.x.rounded()), Int(scaled.y.rounded()), Int(scaled.z.rounded())]
    }

    init(quantized: SIMD3<Int>, at scale: Scalar) {
        self = [Scalar(quantized.x) * scale, Scalar(quantized.y) * scale, Scalar(quantized.z) * scale]
    }
}

public extension SIMD4 {
    var xyz: SIMD3<Scalar> { SIMD3(x, y, z) }
}

// MARK: - Float / Double

public extension SIMD2 where Scalar == Float {
    var asDouble: SIMD2<Double> { SIMD2<Double>(self) }
}

public extension SIMD3 where Scalar == Float {
    var asDouble: SIMD3<Double> { SIMD3<Double>(self) }

    /// Two unit vectors perpendicular to this one and to each other, or nil for a zero vector.
    func orthogonalAxes() -> (SIMD3<Float>, SIMD3<Float>)? {
        guard let norm = self.normalized() else { return nil }
        let majorAxis = self.absoluteValue.argmax
        var jank = SIMD3<Float>.zero
        jank[(majorAxis + 1) % 3] = 1
        guard let second = norm.cross(jank).normalized() else { return nil }
        return (second, second.cross(norm))
    }
}

public extension SIMD2 where Scalar == Double {
    var asFloat: SIMD2<Float> { SIMD2<Float>(self) }
}

public extension SIMD3 where Scalar == Double {
    var asFloat: SIMD3<Float> { SIMD3<Float>(self) }
}
