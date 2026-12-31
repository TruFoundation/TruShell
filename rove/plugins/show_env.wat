;; Logs the name of an environment variable, then its value.
(module
  (memory (export "memory") 1)
  (func $log (import "env" "host_log") (param i32 i32))
  (func $get_env (import "env" "host_get_env") (param i32 i32 i32 i32) (result i32))
  (func (export "run") (param $ptr i32) (param $len i32)
    (local $found i32)
    (call $log (local.get $ptr) (local.get $len))
    (local.set $found
      (call $get_env (local.get $ptr) (local.get $len) (i32.const 4096) (i32.const 1024)))
    (call $log (i32.const 4096) (local.get $found))))
