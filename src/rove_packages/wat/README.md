# wat

Runs small WebAssembly modules written as text (`.wat`), in Rove. Made
for TruShell's plugins: one memory, `i32` values, host functions,
exports, data segments, blocks, loops and ifs, with a step limit.

```rove
use wat

let m = wat.parse(source)?
let inst = wat.instantiate(m, {"env.host_log": log})?
let results = wat.call_export(inst, "run", [1024, 5])?
```

Binary `.wasm` files and the other value types (`i64`, `f32`, `f64`)
aren't supported yet.
