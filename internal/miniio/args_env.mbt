// Copyright 2026 International Digital Economy Academy
//
// Licensed under the Apache License, Version 2.0 (the "License");
// you may not use this file except in compliance with the License.
// You may obtain a copy of the License at
//
//     http://www.apache.org/licenses/LICENSE-2.0
//
// Unless required by applicable law or agreed to in writing, software
// distributed under the License is distributed on an "AS IS" BASIS,
// WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
// See the License for the specific language governing permissions and
// limitations under the License.

///|
fn args_sizes_get_ffi(argc : Int32, size : Int32) -> UInt32 = "wasi_snapshot_preview1" "args_sizes_get"

///|
fn args_sizes_get() -> (Int32, Int32) raise Errno {
  let argc_ptr = malloc(4)
  defer free(argc_ptr)
  let size_ptr = malloc(4)
  defer free(size_ptr)
  check_errno(args_sizes_get_ffi(argc_ptr, size_ptr))
  (load32(argc_ptr), load32(size_ptr))
}

///|
fn args_get_ffi(argv : Int32, argv_buf : Int32) -> UInt32 = "wasi_snapshot_preview1" "args_get"

///|
pub fn args_get() -> Array[String] raise Errno {
  let (argc, size) = args_sizes_get()
  if argc == 0 {
    return []
  }
  let argv_ptr = malloc(argc * 4)
  defer free(argv_ptr)
  let argv_buf = Bytes::make(size, b'\x00')
  let argv_buf_ptr = bytes2ptr(argv_buf)
  defer free(argv_buf_ptr)
  check_errno(args_get_ffi(argv_ptr, argv_buf_ptr))
  let args = []
  for i in 0..<argc {
    let start = load32(argv_ptr + i * 4) - argv_buf_ptr
    let end = if i == argc - 1 {
      size
    } else {
      load32(argv_ptr + (i + 1) * 4) - argv_buf_ptr
    }
    let len = end - start - 1
    args.push(argv_buf[start:start + len] |> @encoding/utf8.decode_lossy())
  }
  args
}

///|
fn environ_sizes_get_ffi(argc : Int32, size : Int32) -> UInt32 = "wasi_snapshot_preview1" "environ_sizes_get"

///|
fn environ_sizes_get() -> (Int32, Int32) raise Errno {
  let argc_ptr = malloc(4)
  defer free(argc_ptr)
  let size_ptr = malloc(4)
  defer free(size_ptr)
  check_errno(environ_sizes_get_ffi(argc_ptr, size_ptr))
  (load32(argc_ptr), load32(size_ptr))
}

///|
fn environ_get_ffi(environ : Int32, environ_buf : Int32) -> UInt32 = "wasi_snapshot_preview1" "environ_get"

///|
fn environ_get() -> Array[(String, String)] raise Errno {
  let (argc, size) = environ_sizes_get()
  if argc == 0 {
    return []
  }
  let environ_ptr = malloc(argc * 4)
  defer free(environ_ptr)
  let environ_buf = Bytes::make(size, b'\x00')
  let environ_buf_ptr = bytes2ptr(environ_buf)
  defer free(environ_buf_ptr)
  check_errno(environ_get_ffi(environ_ptr, environ_buf_ptr))
  let envs = []
  for i in 0..<argc {
    let start = load32(environ_ptr + i * 4) - environ_buf_ptr
    let end = if i == argc - 1 {
      size
    } else {
      load32(environ_ptr + (i + 1) * 4) - environ_buf_ptr
    }
    let len = end - start - 1
    let entry = environ_buf[start:start + len] |> @encoding/utf8.decode_lossy()
    guard entry.split("=").collect() is [key, .. value] else { continue }
    envs.push(
      (key.to_owned(), value.iter().map(fn(part) { part.to_owned() }).join("=")),
    )
  }
  envs
}

///|
pub fn get_env_vars() -> Map[String, String] raise Errno {
  let envs = environ_get()
  let result : Map[String, String] = Map([], capacity=envs.length())
  for entry in envs {
    let (key, value) = entry
    result.set(key, value)
  }
  result
}

///|
fn proc_exit_ffi(rval : UInt32) = "wasi_snapshot_preview1" "proc_exit"

///|
pub fn exit(code : Int32) -> Unit {
  proc_exit_ffi(code.reinterpret_as_uint())
  panic()
}
