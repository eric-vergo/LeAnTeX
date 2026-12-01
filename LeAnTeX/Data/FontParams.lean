/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic)
-/

/-!
# KaTeX's font parameters

The TeX font parameters σ and ξ (the `fontdimen`s of `cmsy` and `cmex`) and the additions of KaTeX,
for text, script and scriptscript size. They come from `sigmasAndXis` in `fontMetrics.ts` of KaTeX.
The file also has the characters that KaTeX measures with the metrics of a look-alike
(`extraCharacterMap`).

`tools/gen-layout-tables.mjs` generates this file from KaTeX 0.19.1. Do not edit it by hand.

## References

* KaTeX (MIT license, see `LICENSE-KaTeX`): <https://github.com/KaTeX/KaTeX>.
-/

namespace LeAnTeX.Data

/-- Each parameter's value at text, script and scriptscript size, in 1e-5 em. -/
def fontParamList : Array (String × Int × Int × Int) := #[
  ("slant", 25000, 25000, 25000),
  ("space", 0, 0, 0),
  ("stretch", 0, 0, 0),
  ("shrink", 0, 0, 0),
  ("xHeight", 43100, 43100, 43100),
  ("quad", 100000, 117100, 147200),
  ("extraSpace", 0, 0, 0),
  ("num1", 67700, 73200, 92500),
  ("num2", 39400, 38400, 38700),
  ("num3", 44400, 47100, 50400),
  ("denom1", 68600, 75200, 102500),
  ("denom2", 34500, 34400, 53200),
  ("sup1", 41300, 50300, 50400),
  ("sup2", 36300, 43100, 40400),
  ("sup3", 28900, 28600, 29400),
  ("sub1", 15000, 14300, 20000),
  ("sub2", 24700, 28600, 40000),
  ("supDrop", 38600, 35300, 49400),
  ("subDrop", 5000, 7100, 10000),
  ("delim1", 239000, 170000, 198000),
  ("delim2", 101000, 115700, 142000),
  ("axisHeight", 25000, 25000, 25000),
  ("defaultRuleThickness", 4000, 4900, 4900),
  ("bigOpSpacing1", 11100, 11100, 11100),
  ("bigOpSpacing2", 16600, 16600, 16600),
  ("bigOpSpacing3", 20000, 20000, 20000),
  ("bigOpSpacing4", 60000, 61100, 61100),
  ("bigOpSpacing5", 10000, 14300, 14300),
  ("sqrtRuleThickness", 4000, 4000, 4000),
  ("ptPerEm", 1000000, 1000000, 1000000),
  ("doubleRuleSep", 20000, 20000, 20000),
  ("arrayRuleWidth", 4000, 4000, 4000),
  ("fboxsep", 30000, 30000, 30000),
  ("fboxrule", 4000, 4000, 4000)
]

/-- Characters without metrics of their own and the look-alike whose metrics they take. -/
def extraCharacterList : Array (Nat × Nat) := #[
  (0xC5, 0x41),
  (0xD0, 0x44),
  (0xDE, 0x6F),
  (0xE5, 0x61),
  (0xF0, 0x64),
  (0xFE, 0x6F),
  (0x410, 0x41),
  (0x411, 0x42),
  (0x412, 0x42),
  (0x413, 0x46),
  (0x414, 0x41),
  (0x415, 0x45),
  (0x416, 0x4B),
  (0x417, 0x33),
  (0x418, 0x4E),
  (0x419, 0x4E),
  (0x41A, 0x4B),
  (0x41B, 0x4E),
  (0x41C, 0x4D),
  (0x41D, 0x48),
  (0x41E, 0x4F),
  (0x41F, 0x4E),
  (0x420, 0x50),
  (0x421, 0x43),
  (0x422, 0x54),
  (0x423, 0x79),
  (0x424, 0x4F),
  (0x425, 0x58),
  (0x426, 0x55),
  (0x427, 0x68),
  (0x428, 0x57),
  (0x429, 0x57),
  (0x42A, 0x42),
  (0x42B, 0x58),
  (0x42C, 0x42),
  (0x42D, 0x33),
  (0x42E, 0x58),
  (0x42F, 0x52),
  (0x430, 0x61),
  (0x431, 0x62),
  (0x432, 0x61),
  (0x433, 0x72),
  (0x434, 0x79),
  (0x435, 0x65),
  (0x436, 0x6D),
  (0x437, 0x65),
  (0x438, 0x6E),
  (0x439, 0x6E),
  (0x43A, 0x6E),
  (0x43B, 0x6E),
  (0x43C, 0x6D),
  (0x43D, 0x6E),
  (0x43E, 0x6F),
  (0x43F, 0x6E),
  (0x440, 0x70),
  (0x441, 0x63),
  (0x442, 0x6F),
  (0x443, 0x79),
  (0x444, 0x62),
  (0x445, 0x78),
  (0x446, 0x6E),
  (0x447, 0x6E),
  (0x448, 0x77),
  (0x449, 0x77),
  (0x44A, 0x61),
  (0x44B, 0x6D),
  (0x44C, 0x61),
  (0x44D, 0x65),
  (0x44E, 0x6D),
  (0x44F, 0x72)
]

end LeAnTeX.Data
