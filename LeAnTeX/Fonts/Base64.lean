/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic)
-/

/-!
# Base64

Bytes as text and back (RFC 4648, the standard alphabet, with padding). An embedded font is a
string literal in this form, because a Lean string cannot hold arbitrary bytes.

## Main definitions

* `LeAnTeX.Fonts.Base64.encode`: the text of the bytes.
* `LeAnTeX.Fonts.Base64.decode?`: the bytes of a text, or `none` if the text is not the
  encoding of bytes.

## Main statements

The tests check `decode? (encode b) = some b` on byte arrays of every length class and on every
font file.
-/

namespace LeAnTeX.Fonts.Base64

/-- The 64 characters, by value. -/
def alphabet : ByteArray :=
  "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/".toUTF8

/-- Byte `i` of `b`, or 0 past its end. -/
@[inline] def byteAt (b : ByteArray) (i : Nat) : UInt8 := if h : i < b.size then b[i] else 0

/-- The padding character `=`. -/
def pad : UInt8 := 61

/-- The value of each byte that is a character of the alphabet. The value is 255 for the other
bytes. -/
def values : ByteArray := Id.run do
  let mut t := ByteArray.mk (Array.replicate 256 255)
  for i in [0:64] do
    let k := (byteAt alphabet i).toNat
    if h : k < t.size then t := t.set k i.toUInt8
  return t

/-- The text of the bytes: four characters for each three bytes, with `=` at the end when the
number of bytes is not a multiple of three. -/
def encode (b : ByteArray) : String := Id.run do
  let a := alphabet
  let char := fun (w : UInt32) (shift : UInt32) => byteAt a ((w >>> shift) &&& 63).toNat
  let n := b.size / 3
  let mut out := ByteArray.emptyWithCapacity ((b.size + 2) / 3 * 4)
  for i in [0:n] do
    let w := ((byteAt b (3 * i)).toUInt32 <<< 16) ||| ((byteAt b (3 * i + 1)).toUInt32 <<< 8) |||
      (byteAt b (3 * i + 2)).toUInt32
    out := (((out.push (char w 18)).push (char w 12)).push (char w 6)).push (char w 0)
  if b.size - 3 * n == 1 then
    let w := (byteAt b (3 * n)).toUInt32 <<< 16
    out := (((out.push (char w 18)).push (char w 12)).push pad).push pad
  else if b.size - 3 * n == 2 then
    let w := ((byteAt b (3 * n)).toUInt32 <<< 16) ||| ((byteAt b (3 * n + 1)).toUInt32 <<< 8)
    out := (((out.push (char w 18)).push (char w 12)).push (char w 6)).push pad
  return (String.fromUTF8? out).getD ""

/-- The bytes of a text, or `none` if the text is not what `encode` writes: its length is not a
multiple of four, it has a character outside the alphabet, or its padding is wrong. -/
def decode? (s : String) : Option ByteArray := Id.run do
  let src := s.toUTF8
  if src.size % 4 != 0 then return none
  if src.size == 0 then return some ByteArray.empty
  let t := values
  -- the last group can have padding; the groups before it cannot
  let full := src.size / 4 - 1
  let mut out := ByteArray.emptyWithCapacity (src.size / 4 * 3)
  let mut bad : UInt8 := 0
  let mut i : Nat := 0
  for _ in [0:full] do
    let a := byteAt t (byteAt src i).toNat
    let b := byteAt t (byteAt src (i + 1)).toNat
    let c := byteAt t (byteAt src (i + 2)).toNat
    let d := byteAt t (byteAt src (i + 3)).toNat
    -- a value of 255 has the two high bits that no character of the alphabet has
    bad := bad ||| a ||| b ||| c ||| d
    let w := (a.toUInt32 <<< 18) ||| (b.toUInt32 <<< 12) ||| (c.toUInt32 <<< 6) ||| d.toUInt32
    out := ((out.push (w >>> 16).toUInt8).push (w >>> 8).toUInt8).push w.toUInt8
    i := i + 4
  if bad &&& 0xC0 != 0 then return none
  let a := byteAt t (byteAt src i).toNat
  let b := byteAt t (byteAt src (i + 1)).toNat
  let c3 := byteAt src (i + 2)
  let c4 := byteAt src (i + 3)
  let c := byteAt t c3.toNat
  let d := byteAt t c4.toNat
  if a == 255 || b == 255 then return none
  let w := (a.toUInt32 <<< 18) ||| (b.toUInt32 <<< 12)
  if c3 == pad && c4 == pad then
    -- one byte: the four low bits of the second character are not used
    if b &&& 15 != 0 then return none
    return some (out.push (w >>> 16).toUInt8)
  if c == 255 then return none
  let w := w ||| (c.toUInt32 <<< 6)
  if c4 == pad then
    if c &&& 3 != 0 then return none
    return some ((out.push (w >>> 16).toUInt8).push (w >>> 8).toUInt8)
  if d == 255 then return none
  let w := w ||| d.toUInt32
  return some (((out.push (w >>> 16).toUInt8).push (w >>> 8).toUInt8).push w.toUInt8)

end LeAnTeX.Fonts.Base64
