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
pub(all) enum Mode {
  ReadOnly
  WriteOnly
  ReadWrite
}

///|
pub(all) enum CreateMode {
  OpenExisting
  TruncateExisting
  OpenOrCreate
  CreateOrTruncate
  CreateNew
}

///|
pub(all) enum FileKind {
  Regular
  Directory
}

///|
#derive(Eq)
pub(all) suberror Errno {
  Success
  TooBig
  Acces
  Addrinuse
  Addrnotavail
  Afnosupport
  Again
  Already
  Badf
  Badmsg
  Busy
  Canceled
  Child
  Connaborted
  Connrefused
  Connreset
  Deadlock
  Destaddrreq
  Dom
  Dquot
  Exist
  Fault
  Fbig
  Hostunreach
  Idrm
  Ilseq
  Inprogress
  Intr
  Inval
  IO
  Isconn
  Isdir
  Loop
  Mfile
  Mlink
  Msgsize
  Multihop
  Nametoolong
  Netdown
  Netreset
  Netunreach
  Nfile
  Nobufs
  Nodev
  Noent
  Noexec
  Nolck
  Nolink
  Nomem
  Nomsg
  Noprotoopt
  Nospc
  Nosys
  Notconn
  Notdir
  Notempty
  Notrecoverable
  Notsock
  Notsup
  Notty
  Nxio
  Overflow
  Ownerdead
  Perm
  Pipe
  Proto
  Protonosupport
  Prototype
  Range
  Rofs
  Spipe
  Srch
  Stale
  Timedout
  Txtbsy
  Xdev
  Notcapable
}

///|
pub impl Show for Errno with fn output(self, logger) {
  let name = match self {
    Success => "Success"
    TooBig => "TooBig"
    Acces => "Acces"
    Addrinuse => "Addrinuse"
    Addrnotavail => "Addrnotavail"
    Afnosupport => "Afnosupport"
    Again => "Again"
    Already => "Already"
    Badf => "Badf"
    Badmsg => "Badmsg"
    Busy => "Busy"
    Canceled => "Canceled"
    Child => "Child"
    Connaborted => "Connaborted"
    Connrefused => "Connrefused"
    Connreset => "Connreset"
    Deadlock => "Deadlock"
    Destaddrreq => "Destaddrreq"
    Dom => "Dom"
    Dquot => "Dquot"
    Exist => "Exist"
    Fault => "Fault"
    Fbig => "Fbig"
    Hostunreach => "Hostunreach"
    Idrm => "Idrm"
    Ilseq => "Ilseq"
    Inprogress => "Inprogress"
    Intr => "Intr"
    Inval => "Inval"
    IO => "IO"
    Isconn => "Isconn"
    Isdir => "Isdir"
    Loop => "Loop"
    Mfile => "Mfile"
    Mlink => "Mlink"
    Msgsize => "Msgsize"
    Multihop => "Multihop"
    Nametoolong => "Nametoolong"
    Netdown => "Netdown"
    Netreset => "Netreset"
    Netunreach => "Netunreach"
    Nfile => "Nfile"
    Nobufs => "Nobufs"
    Nodev => "Nodev"
    Noent => "Noent"
    Noexec => "Noexec"
    Nolck => "Nolck"
    Nolink => "Nolink"
    Nomem => "Nomem"
    Nomsg => "Nomsg"
    Noprotoopt => "Noprotoopt"
    Nospc => "Nospc"
    Nosys => "Nosys"
    Notconn => "Notconn"
    Notdir => "Notdir"
    Notempty => "Notempty"
    Notrecoverable => "Notrecoverable"
    Notsock => "Notsock"
    Notsup => "Notsup"
    Notty => "Notty"
    Nxio => "Nxio"
    Overflow => "Overflow"
    Ownerdead => "Ownerdead"
    Perm => "Perm"
    Pipe => "Pipe"
    Proto => "Proto"
    Protonosupport => "Protonosupport"
    Prototype => "Prototype"
    Range => "Range"
    Rofs => "Rofs"
    Spipe => "Spipe"
    Srch => "Srch"
    Stale => "Stale"
    Timedout => "Timedout"
    Txtbsy => "Txtbsy"
    Xdev => "Xdev"
    Notcapable => "Notcapable"
  }
  logger.write_string(name)
}

///|
fn Errno::from_value(value : UInt32) -> Errno? {
  match value {
    0 => Some(Success)
    1 => Some(TooBig)
    2 => Some(Acces)
    3 => Some(Addrinuse)
    4 => Some(Addrnotavail)
    5 => Some(Afnosupport)
    6 => Some(Again)
    7 => Some(Already)
    8 => Some(Badf)
    9 => Some(Badmsg)
    10 => Some(Busy)
    11 => Some(Canceled)
    12 => Some(Child)
    13 => Some(Connaborted)
    14 => Some(Connrefused)
    15 => Some(Connreset)
    16 => Some(Deadlock)
    17 => Some(Destaddrreq)
    18 => Some(Dom)
    19 => Some(Dquot)
    20 => Some(Exist)
    21 => Some(Fault)
    22 => Some(Fbig)
    23 => Some(Hostunreach)
    24 => Some(Idrm)
    25 => Some(Ilseq)
    26 => Some(Inprogress)
    27 => Some(Intr)
    28 => Some(Inval)
    29 => Some(IO)
    30 => Some(Isconn)
    31 => Some(Isdir)
    32 => Some(Loop)
    33 => Some(Mfile)
    34 => Some(Mlink)
    35 => Some(Msgsize)
    36 => Some(Multihop)
    37 => Some(Nametoolong)
    38 => Some(Netdown)
    39 => Some(Netreset)
    40 => Some(Netunreach)
    41 => Some(Nfile)
    42 => Some(Nobufs)
    43 => Some(Nodev)
    44 => Some(Noent)
    45 => Some(Noexec)
    46 => Some(Nolck)
    47 => Some(Nolink)
    48 => Some(Nomem)
    49 => Some(Nomsg)
    50 => Some(Noprotoopt)
    51 => Some(Nospc)
    52 => Some(Nosys)
    53 => Some(Notconn)
    54 => Some(Notdir)
    55 => Some(Notempty)
    56 => Some(Notrecoverable)
    57 => Some(Notsock)
    58 => Some(Notsup)
    59 => Some(Notty)
    60 => Some(Nxio)
    61 => Some(Overflow)
    62 => Some(Ownerdead)
    63 => Some(Perm)
    64 => Some(Pipe)
    65 => Some(Proto)
    66 => Some(Protonosupport)
    67 => Some(Prototype)
    68 => Some(Range)
    69 => Some(Rofs)
    70 => Some(Spipe)
    71 => Some(Srch)
    72 => Some(Stale)
    73 => Some(Timedout)
    74 => Some(Txtbsy)
    75 => Some(Xdev)
    76 => Some(Notcapable)
    _ => None
  }
}

///|
fn check_errno(code : UInt32) -> Unit raise Errno {
  let errno = Errno::from_value(code).unwrap()
  if errno != Success {
    raise errno
  }
}

///|
priv struct Size(UInt32)

///|
priv struct DirCookie(UInt64)

///|
priv struct Rights(UInt64)

///|
fn Rights::new() -> Rights {
  0
}

///|
priv enum Right {
  Fd_read
  Fd_seek
  Fd_tell
  Fd_write
  Fd_readdir
  Fd_filestat_set_size
}

///|
fn Right::value(self : Right) -> UInt64 {
  match self {
    Fd_read => 1UL << 1
    Fd_seek => 1UL << 2
    Fd_tell => 1UL << 5
    Fd_write => 1UL << 6
    Fd_readdir => 1UL << 14
    Fd_filestat_set_size => 1UL << 22
  }
}

///|
fn Rights::set(self : Rights, right : Right) -> Rights {
  self.0 | right.value()
}

///|
priv struct Fd(Int32)

///|
struct File {
  fd : Fd
}

///|
pub let stdin : File = { fd: Fd(0), }

///|
pub let stdout : File = { fd: Fd(1), }

///|
pub let stderr : File = { fd: Fd(2), }

///|
struct Data(Bytes)

///|
pub fn Data::binary(self : Data) -> Bytes {
  self.0
}

///|
pub fn Data::text(self : Data) -> String raise {
  @encoding/utf8.decode(self.0)
}

///|
priv struct FdFlags(UInt32)

///|
fn FdFlags::new() -> FdFlags {
  0
}

///|
priv enum FdFlag {
  Append
}

///|
fn FdFlag::value(self : FdFlag) -> UInt32 {
  match self {
    Append => 1
  }
}

///|
fn FdFlags::set(self : FdFlags, flag : FdFlag) -> FdFlags {
  self.0 | flag.value()
}

///|
priv struct LookupFlags(UInt32)

///|
fn LookupFlags::new() -> LookupFlags {
  0
}

///|
fn LookupFlags::symlink_follow(self : LookupFlags) -> LookupFlags {
  self.0 | 1
}

///|
priv struct OpenFlags(UInt32)

///|
fn OpenFlags::new() -> OpenFlags {
  0
}

///|
priv enum OpenFlag {
  Create
  Directory
  Excl
  Trunc
}

///|
fn OpenFlag::value(self : OpenFlag) -> UInt32 {
  match self {
    Create => 1
    Directory => 2
    Excl => 4
    Trunc => 8
  }
}

///|
fn OpenFlags::set(self : OpenFlags, flag : OpenFlag) -> OpenFlags {
  self.0 | flag.value()
}

///|
fn CreateMode::to_open_flags(self : CreateMode) -> OpenFlags {
  match self {
    OpenExisting => OpenFlags::new()
    TruncateExisting => OpenFlags::new() |> OpenFlags::set(Trunc)
    OpenOrCreate => OpenFlags::new() |> OpenFlags::set(Create)
    CreateOrTruncate =>
      OpenFlags::new() |> OpenFlags::set(Create) |> OpenFlags::set(Trunc)
    CreateNew =>
      OpenFlags::new() |> OpenFlags::set(Create) |> OpenFlags::set(Excl)
  }
}

///|
priv struct PreStatDir {
  pr_name_len : Size
}

///|
priv enum PreStat {
  Dir(PreStatDir)
}
