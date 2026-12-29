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
fn[X] with_closed_fd(fd : Fd, work : (Fd) -> X raise Errno) -> X raise Errno {
  let result : Result[X, Errno] = Ok(work(fd)) catch { e => Err(e) }
  fd.fd_close()
  match result {
    Ok(value) => value
    Err(err) => raise err
  }
}

///|
fn[X] with_closed_file(
  file : File,
  work : (File) -> X raise Errno,
) -> X raise Errno {
  let result : Result[X, Errno] = Ok(work(file)) catch { e => Err(e) }
  file.close()
  match result {
    Ok(value) => value
    Err(err) => raise err
  }
}

///|
fn path_open_ffi(
  dirfd : Int32,
  dirflags : UInt32,
  path : Int32,
  path_len : Int32,
  oflags : UInt32,
  fs_rights_base : UInt64,
  fs_rights_inheriting : UInt64,
  fs_flags : UInt32,
  fd : Int32,
) -> UInt32 = "wasi_snapshot_preview1" "path_open"

///|
fn Fd::path_open(
  self : Fd,
  dirflags : LookupFlags,
  path : String,
  oflags : OpenFlags,
  fs_rights_base : Rights,
  fs_rights_inheriting : Rights,
  fs_flags : FdFlags,
) -> Fd raise Errno {
  let path_bytes = @encoding/utf8.encode(path)
  let path_ptr = bytes2ptr(path_bytes)
  defer free(path_ptr)
  let fd_ptr = malloc(4)
  defer free(fd_ptr)
  check_errno(
    path_open_ffi(
      self.0,
      dirflags.0,
      path_ptr,
      path_bytes.length(),
      oflags.0,
      fs_rights_base.0,
      fs_rights_inheriting.0,
      fs_flags.0,
      fd_ptr,
    ),
  )
  Fd(load32(fd_ptr))
}

///|
fn path_create_directory_ffi(
  fd : Int32,
  path : Int32,
  path_len : Int32,
) -> UInt32 = "wasi_snapshot_preview1" "path_create_directory"

///|
fn Fd::path_create_directory(self : Fd, path : String) -> Unit raise Errno {
  let path_bytes = @encoding/utf8.encode(path)
  let path_ptr = bytes2ptr(path_bytes)
  defer free(path_ptr)
  check_errno(path_create_directory_ffi(self.0, path_ptr, path_bytes.length()))
}

///|
fn list_preopens() -> Array[(String, Fd)] raise Errno {
  let dirs = []
  for fd = 3; ; fd = fd + 1 {
    let prestat = Some(Fd(fd).fd_prestat_get()) catch {
      Badf => None
      e => raise e
    }
    if prestat is None {
      break
    }
    dirs.push((Fd(fd).fd_prestat_dir_name(), Fd(fd)))
  }
  dirs
}

///|
fn resolve_path(path : StringView) -> (Fd, String) raise Errno {
  let preopens = list_preopens()
  let mut best_fd = Fd(0)
  let mut best_path = ""
  let mut best_len = -1
  for entry in preopens {
    let (dir_name, fd) = entry
    if path is ['/', .. path] {
      if dir_name == "/" {
        best_fd = fd
        best_path = if path == "" { "." } else { path.to_owned() }
        best_len = 1
        continue
      }
      if !dir_name.has_prefix("/") {
        continue
      }
    } else {
      if dir_name.has_prefix("/") {
        continue
      }
      if dir_name == "." {
        if best_len < 0 {
          best_fd = fd
          best_path = if path == "" { "." } else { path.to_owned() }
          best_len = 0
        }
        continue
      }
    }
    if path == dir_name {
      let len = dir_name.length()
      if len > best_len {
        best_fd = fd
        best_path = "."
        best_len = len
      }
    } else if path.has_prefix(dir_name + "/") {
      let len = dir_name.length()
      if len > best_len {
        best_fd = fd
        best_path = path[dir_name.length() + 1:].to_owned()
        best_len = len
      }
    }
  }
  if best_len < 0 {
    raise Noent
  }
  (best_fd, best_path)
}

///|
fn file_rights(mode : Mode, can_resize : Bool) -> Rights {
  let mut rights = Rights::new() |> Rights::set(Fd_seek) |> Rights::set(Fd_tell)
  if mode is ReadOnly || mode is ReadWrite {
    rights = rights |> Rights::set(Fd_read)
  }
  if mode is WriteOnly || mode is ReadWrite {
    rights = rights |> Rights::set(Fd_write)
  }
  if can_resize {
    rights = rights |> Rights::set(Fd_filestat_set_size)
  }
  rights
}

///|
pub fn open(
  path : StringView,
  mode~ : Mode = ReadOnly,
  append~ : Bool = false,
  create_mode~ : CreateMode = OpenExisting,
  follow_symlink~ : Bool = true,
) -> File raise Errno {
  let (base_fd, relative_path) = resolve_path(path)
  let lookup_flags = if follow_symlink {
    LookupFlags::new().symlink_follow()
  } else {
    LookupFlags::new()
  }
  let oflags = create_mode.to_open_flags()
  let mut fdflags = FdFlags::new()
  if append {
    fdflags = fdflags |> FdFlags::set(Append)
  }
  let needs_resize = mode is WriteOnly || mode is ReadWrite
  {
    fd: base_fd.path_open(
      lookup_flags,
      relative_path,
      oflags,
      file_rights(mode, needs_resize),
      Rights::new(),
      fdflags,
    ),
  }
}

///|
fn open_dir(
  path : StringView,
  lookup_flags~ : LookupFlags = LookupFlags::new(),
) -> Fd raise Errno {
  let (base_fd, relative_path) = resolve_path(path)
  let rights = Rights::new() |> Rights::set(Fd_read) |> Rights::set(Fd_readdir)
  let oflags = OpenFlags::new() |> OpenFlags::set(Directory)
  base_fd.path_open(
    lookup_flags,
    relative_path,
    oflags,
    rights,
    rights,
    FdFlags::new(),
  )
}

///|
pub fn mkdir(path : StringView) -> Unit raise Errno {
  let (base_fd, relative_path) = resolve_path(path)
  base_fd.path_create_directory(relative_path)
}

///|
pub fn readdir(
  path : StringView,
  include_hidden~ : Bool = true,
  sort~ : Bool = false,
  follow_symlink~ : Bool = true,
) -> Array[String] raise Errno {
  let lookup_flags = if follow_symlink {
    LookupFlags::new().symlink_follow()
  } else {
    LookupFlags::new()
  }
  let fd = open_dir(path, lookup_flags~)
  let names = with_closed_fd(fd, fd => {
    let result : Array[String] = []
    let mut cookie : DirCookie = DirCookie(0)
    let mut current_size = 4096
    while true {
      let (entries, more) = fd.fd_readdir(
        cookie~,
        buffer=Bytes::make(current_size, 0),
      )
      if entries.length() == 0 {
        if more {
          current_size = current_size * 2
          if current_size > 1_048_576 {
            raise Range
          }
          continue
        }
        break
      }
      for entry in entries {
        let (name, _) = entry
        if name == "." || name == ".." {
          continue
        }
        if include_hidden || !name.has_prefix(".") {
          result.push(name)
        }
      }
      cookie = entries[entries.length() - 1].1
      if !more {
        break
      }
    }
    result
  })
  if sort {
    names.sort()
  }
  names
}

///|
pub fn kind(path : StringView) -> FileKind raise Errno {
  try {
    ignore(readdir(path, include_hidden=true, sort=false))
    Directory
  } catch {
    Notdir => {
      let file = open(path, mode=ReadOnly)
      file.close()
      Regular
    }
    Acces | Perm =>
      try {
        let file = open(path, mode=ReadOnly)
        file.close()
        Regular
      } catch {
        Isdir => Directory
        e => raise e
      }
    e => raise e
  }
}

///|
pub fn exists(path : StringView) -> Bool raise Errno {
  try {
    ignore(kind(path))
    true
  } catch {
    Noent | Notdir => false
    Acces | Perm => true
    e => raise e
  }
}

///|
pub fn is_dir(path : StringView) -> Bool raise Errno {
  kind(path) is Directory
}

///|
pub fn is_file(path : StringView) -> Bool raise Errno {
  kind(path) is Regular
}

///|
pub fn read_file(path : StringView) -> Data raise Errno {
  let file = open(path, mode=ReadOnly)
  with_closed_file(file, file => file.read_all())
}

///|
pub fn read_text_file(path : StringView) -> String raise Errno {
  let data = read_file(path)
  data.text() catch {
    _ => raise IO
  }
}

///|
fn default_create_mode(append : Bool, create_mode : CreateMode?) -> CreateMode {
  match create_mode {
    Some(mode) => mode
    None if append => OpenOrCreate
    None => CreateOrTruncate
  }
}

///|
pub fn write_file(
  path : StringView,
  data : BytesView,
  append~ : Bool = false,
  create_mode? : CreateMode,
) -> Unit raise Errno {
  let create_mode = default_create_mode(append, create_mode)
  let file = open(path, mode=WriteOnly, append~, create_mode~)
  with_closed_file(file, file => file.write_all(data))
}

///|
pub fn write_text_file(
  path : StringView,
  text : StringView,
  append~ : Bool = false,
  create_mode? : CreateMode,
) -> Unit raise Errno {
  let create_mode = default_create_mode(append, create_mode)
  write_file(path, @encoding/utf8.encode(text)[:], append~, create_mode~)
}
