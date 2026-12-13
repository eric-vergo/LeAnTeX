#!/bin/bash
# Released under Apache 2.0 license as described in the file LICENSE.
# Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic)
#
# Checks that the build compares the font files with the manifest again on a tree that is
# already built. It copies the repository (with its build tree) to SCRATCH/warm, builds
# `LeAnTeXFonts` there, and then, for each case, changes an input and builds again: the build
# must fail. It changes nothing in the repository. `lake test` makes the same changes and builds
# the target `fontText` only (`wiringChecks` in `LeAnTeXTest/PureChecks.lean`); this script
# builds the whole library each time.
#
# Usage, from the repository root:  tools/font-tamper-check.sh SCRATCH
# Exit status 0 if every change is refused and the restored tree builds.
set -u
scratch=${1:?usage: tools/font-tamper-check.sh SCRATCH}
repo=$(pwd); w=$scratch/warm; keep=$scratch/tamper-keep
rm -rf "$w" "$keep"; mkdir -p "$scratch" "$keep"; cp -c -R "$repo" "$w" 2>/dev/null || cp -R "$repo" "$w"
cd "$w" || exit 2
lake build LeAnTeXFonts >/dev/null 2>&1 || { echo "SETUP FAIL: the copy does not build"; exit 2; }
d=fonts/newcomputermodern; bad=0
try() { if lake build LeAnTeXFonts >/dev/null 2>&1; then echo "NOT DETECTED: $1"; bad=1; else echo "refused: $1"; fi; }
cp $d/NewCM10-Bold.otf "$keep/bold.otf"; cp fonts/MANIFEST.tsv "$keep/manifest.tsv"
printf '\x00' | dd of=$d/NewCM10-Bold.otf bs=1 seek=5000 conv=notrunc 2>/dev/null; try "a changed font byte"
cp "$keep/bold.otf" $d/NewCM10-Bold.otf
sed -i.bak 's/^\(NewCM10-Bold.otf	[0-9]*	\)4/\15/' fonts/MANIFEST.tsv; rm -f fonts/MANIFEST.tsv.bak; try "a changed manifest hash"
cp "$keep/manifest.tsv" fonts/MANIFEST.tsv
cp $d/NewCM10-Bold.otf $d/Extra.otf; try "an added font that the manifest does not list"; rm $d/Extra.otf
cp $d/NewCM10-Bold.otf $d/Extra.OTF; try "an added font named *.OTF"; rm $d/Extra.OTF
mkdir $d/sub; cp $d/NewCM10-Bold.otf $d/sub/Extra.ttf; try "an added font in a folder below"; rm -r $d/sub
mv $d/NewCM08-Regular.otf "$keep/moved.otf"; try "a removed listed font"; mv "$keep/moved.otf" $d/NewCM08-Regular.otf
sed -n 3p fonts/MANIFEST.tsv >> fonts/MANIFEST.tsv; try "a manifest row two times"; cp "$keep/manifest.tsv" fonts/MANIFEST.tsv
if lake build LeAnTeXFonts >/dev/null 2>&1; then echo "restored tree builds"; else echo "RESTORED TREE FAILS"; bad=1; fi
cd "$repo"; rm -rf "$w" "$keep"
exit $bad
