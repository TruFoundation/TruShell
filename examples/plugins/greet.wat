;; Greets whoever its input names, using a text kept in its own memory.
(module
  (memory (export "memory") 1)
  (data (i32.const 0) "Hello, ")
  (func $log (import "env" "host_log") (param i32 i32))
  (func (export "run") (param $ptr i32) (param $len i32)
    (local $i i32)
    ;; copy the input after "Hello, " and end with "!"
    (block $done
      (loop $copy
        (br_if $done (i32.ge_u (local.get $i) (local.get $len)))
        (i32.store8
          (i32.add (i32.const 7) (local.get $i))
          (i32.load8_u (i32.add (local.get $ptr) (local.get $i))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $copy)))
    (i32.store8 (i32.add (i32.const 7) (local.get $len)) (i32.const 33))
    (call $log (i32.const 0) (i32.add (local.get $len) (i32.const 8)))))
