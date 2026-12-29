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
fn fd_close_ffi(fd : Int32) -> UInt32 = "wasi_snapshot_preview1" "fd_close"

///|
fn Fd::fd_close(self : Fd) -> Unit raise Errno {
  check_errno(fd_close_ffi(self.0))
}

///|
fn fd_prestat_get_ffi(fd : Int32, buf : Int32) -> UInt32 = "wasi_snapshot_preview1" "fd_prestat_get"

///|
fn Fd::fd_prestat_get(self : Fd) -> PreStat raise Errno {
  let buf_ptr = malloc(8)
  defer free(buf_ptr)
  check_errno(fd_prestat_get_ffi(self.0, buf_ptr))
  guard load8_u(buf_ptr) is 0 else { raise Inval }
  let size : Size = load32_u(buf_ptr + 4)
  PreStat::Dir({ pr_name_len: size, })
}

///|
fn fd_prestat_dir_name_ffi(
  fd : Int32,
  path : Int32,
  path_len : Int32,
) -> UInt32 = "wasi_snapshot_preview1" "fd_prestat_dir_name"

///|
fn Fd::fd_prestat_dir_name(self : Fd) -> String raise Errno {
  guard self.fd_prestat_get() is Dir({ pr_name_len: Size(size), })
  let buffer = Bytes::make(size.reinterpret_as_int(), b'\x00')
  let buffer_ptr = bytes2ptr(buffer)
  defer free(buffer_ptr)
  check_errno(
    fd_prestat_dir_name_ffi(self.0, buffer_ptr, size.reinterpret_as_int()),
  )
  if buffer is [.. rest, b'\x00'] {
    @encoding/utf8.decode_lossy(rest)
  } else {
    @encoding/utf8.decode_lossy(buffer)
  }
}

///|
fn fd_read_ffi(
  fd : Int32,
  iovs : Int32,
  iovs_len : Int32,
  nread : Int32,
) -> UInt32 = "wasi_snapshot_preview1" "fd_read"

///|
fn Fd::fd_read(self : Fd, iovs : Array[FixedArray[Byte]]) -> Size raise Errno {
  let iovs_ptr = malloc(iovs.length() * 8)
  defer free(iovs_ptr)
  let ptrs = []
  for i, buf in iovs {
    let ptr = byte_array2ptr(buf)
    ptrs.push(ptr)
    store32(iovs_ptr + i * 8, ptr)
    store32(iovs_ptr + i * 8 + 4, buf.length())
  }
  defer (for ptr in ptrs {
    free(ptr)
  })
  let nread_ptr = malloc(4)
  defer free(nread_ptr)
  check_errno(fd_read_ffi(self.0, iovs_ptr, iovs.length(), nread_ptr))
  load32_u(nread_ptr)
}

///|
fn fd_write_ffi(
  fd : Int32,
  iovs : Int32,
  iovs_len : Int32,
  nwritten : Int32,
) -> UInt32 = "wasi_snapshot_preview1" "fd_write"

///|
fn Fd::fd_write(self : Fd, contents : Array[BytesView]) -> Size raise Errno {
  let iovs_ptr = malloc(contents.length() * 8)
  defer free(iovs_ptr)
  let ptrs = []
  for i, content in contents {
    let ptr = bytes2ptr(content.data())
    ptrs.push(ptr)
    store32(iovs_ptr + i * 8, ptr + content.start_offset())
    store32(iovs_ptr + i * 8 + 4, content.length())
  }
  defer (for ptr in ptrs {
    free(ptr)
  })
  let nwritten_ptr = malloc(4)
  defer free(nwritten_ptr)
  check_errno(fd_write_ffi(self.0, iovs_ptr, contents.length(), nwritten_ptr))
  load32_u(nwritten_ptr)
}

///|
fn fd_readdir_ffi(
  fd : Int32,
  buf : Int32,
  buf_len : Int32,
  cookie : UInt64,
  buf_used : Int32,
) -> UInt32 = "wasi_snapshot_preview1" "fd_readdir"

///|
fn Fd::fd_readdir(
  self : Fd,
  cookie~ : DirCookie = DirCookie(0),
  buffer~ : Bytes = Bytes::make(4096, 0),
) -> (Array[(String, DirCookie)], Bool) raise Errno {
  let buffer_ptr = bytes2ptr(buffer)
  defer free(buffer_ptr)
  let used_ptr = malloc(4)
  defer free(used_ptr)
  check_errno(
    fd_readdir_ffi(self.0, buffer_ptr, buffer.length(), cookie.0, used_ptr),
  )
  let used = load32(used_ptr)
  let entries = []
  for i = 0; i < used; {
    if i + 24 > used {
      break (entries, true)
    }
    let next : DirCookie = load64_u(buffer_ptr + i)
    let namlen = load32(buffer_ptr + i + 16)
    if i + 24 + namlen > used {
      break (entries, true)
    }
    entries.push(
      (buffer[i + 24:i + 24 + namlen] |> @encoding/utf8.decode_lossy(), next),
    )
    continue i + 24 + namlen
  } nobreak {
    (entries, used == buffer.length())
  }
}

///|
fn Fd::read_all(self : Fd, chunk_size~ : Int32 = 4096) -> Bytes raise Errno {
  if chunk_size <= 0 {
    raise Inval
  }
  let chunks = []
  let mut total = 0
  while true {
    let buf = FixedArray::make(chunk_size, b'\x00')
    let read = self.fd_read([buf]).0.reinterpret_as_int()
    if read == 0 {
      break
    }
    chunks.push((buf, read))
    total += read
  }
  let result = FixedArray::make(total, b'\x00')
  let mut offset = 0
  for chunk in chunks {
    let (buf, len) = chunk
    result.unsafe_blit(offset, buf, 0, len)
    offset += len
  }
  result.unsafe_reinterpret_as_bytes()
}

///|
fn Fd::write_all(self : Fd, data : BytesView) -> Unit raise Errno {
  let mut view = data
  while view.length() > 0 {
    let written = self.fd_write([view]).0.reinterpret_as_int()
    if written <= 0 {
      raise IO
    }
    view = view[written:]
  }
}

///|
pub fn File::close(self : File) -> Unit raise Errno {
  self.fd.fd_close()
}

///|
pub fn File::read_all(
  self : File,
  chunk_size~ : Int32 = 4096,
) -> Data raise Errno {
  Data(self.fd.read_all(chunk_size~))
}

///|
pub fn File::write_all(self : File, data : BytesView) -> Unit raise Errno {
  self.fd.write_all(data)
}

///|
pub fn File::write_text(self : File, text : StringView) -> Unit raise Errno {
  self.write_all(@encoding/utf8.encode(text)[:])
}
