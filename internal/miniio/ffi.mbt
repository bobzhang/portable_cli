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
extern "wasm" fn store32(offset : Int32, value : Int32) =
  #|(func (param i32) (param i32) local.get 0 local.get 1 i32.store)

///|
extern "wasm" fn load8_u(offset : Int32) -> Int32 =
  #|(func (param i32) (result i32) local.get 0 i32.load8_u)

///|
extern "wasm" fn load32(offset : Int32) -> Int32 =
  #|(func (param i32) (result i32) local.get 0 i32.load)

///|
extern "wasm" fn load32_u(offset : Int32) -> UInt32 =
  #|(func (param i32) (result i32) local.get 0 i32.load)

///|
extern "wasm" fn load64_u(offset : Int32) -> UInt64 =
  #|(func (param i32) (result i64) local.get 0 i64.load)

///|
fn malloc(size : Int32) -> Int32 {
  bytes2ptr(Bytes::make(size, b'\x00'))
}

///|
extern "wasm" fn free(position : Int32) =
  #|(func (param i32) local.get 0 call $moonbit.decref)

///|
#owned(bytes)
extern "wasm" fn byte_array2ptr(bytes : FixedArray[Byte]) -> Int32 =
  #|(func (param i32) (result i32) local.get 0)

///|
#owned(bytes)
extern "wasm" fn bytes2ptr(bytes : Bytes) -> Int32 =
  #|(func (param i32) (result i32) local.get 0)
