# CommonCore

Foundation-free basics shared by the sister packages **LCommon** and **Jynx**. Both depend on
CommonCore and re-export it, so `import LCommon` or `import Jynx` brings these in too. It
builds natively and for WebAssembly.

| File | What |
|---|---|
| `Maths.swift` | `maths.sin`, `maths.sqrt`... for Float and Double, from the platform C library, without exporting the C library's names. |
| `Vector.swift` | `Vec2`/`Vec3`/`Vec4` (aliases for the standard library's SIMD types), plus geometry in two styles: methods for any floating-point scalar (`a.dot(b)`, `v.length`, `v.normalized()` → optional) and free functions on the Float aliases (`dot(a, b)`, `length(v)`, `normalize(v)`). |
| `Transforms.swift` | `Mat3`, `Mat4`, `Quat`. Column-major, column vectors, right-handed, clip depth 0...1. `BitwiseCopyable`: `Mat4` uploads as WGSL's `mat4x4f`. |
| `Color.swift` | `Color` (RGBA Double, Hashable, CSS-valued constants, `hex:`) and `ColorF` (RGB or HSV Float, for color arithmetic). They convert with `Color(colorF)` and `ColorF(color)`. |
| `JSON.swift` | `JSON.encode` / `JSON.decode` for `Codable` values, and `JSONValue`. |
| `Random.swift` | `Random`: seeded (SplitMix64) or per-stream (Philox) generators, ranges, normal distribution, random rotations and colors. |
| `Animation.swift` | `Animated` objects (`AnimationGang`, `AnimationEvent`, `AnimationInterval`) and `AnimationCurve` easing. |

What goes here: small, dependency-free types that more than one sister package needs. Anything
app-specific stays in Jynx, and heavier geometry (meshes, polygons) stays in LCommon.

Sister packages refer to it by path, so check it out next to them (`../CommonCore`).

```bash
swift test
```
