# zcd: numbered cd, errors, plain-cd passthrough.

mkdir -p $T/r/sub $T/r/2
cd $T/r
print x > file

run zls   # 1 2, 2 file, 3 sub
run zcd 3
check "enters numbered dir" "$RC:$PWD" "0:$T/r/sub"

cd $T/r
run zcd 2
check "file: rc 1, stays" \
  "$RC:$PWD:$ERR" "1:$T/r:zcd: not a directory: $T/r/file"

run zcd 9
check "unknown number: rc 1" \
  "$RC:$ERR" "1:zcd: no entry 9 in the last zls"

run zcd sub
check "non-number goes to plain cd" "$RC:$PWD" "0:$T/r/sub"

run zcd -
check "- goes to plain cd" "$RC:$PWD" "0:$T/r"

run zcd -- 2
check "-- 2 enters dir named 2" "$RC:$PWD" "0:$T/r/2"

# the cd runs with the caller's options, not zcd's emulation
out=$(
  setopt autopushd pushdminus
  cd $T/r; cd sub; cd $T/r/2
  zcd -1
  print -r -- $PWD
)
check "-N follows the caller's pushdminus" "$out" "$T/r/sub"

out=$(
  setopt autopushd
  cd $T/r
  zls >/dev/null
  dirs -c
  zcd 3
  print -r -- ${#dirstack}
)
check "zcd N pushes with autopushd" "$out" 1

# zcd NAME: search when builtin cd cannot enter NAME
mkdir -p $T/w/proj/deep $T/w/proj/src $T/w/other/src $T/w/deeper \
  $T/recent1/target-dir $T/recent2/sub $T/recent3
print x > $T/w/proj/deep/notes.txt
print x > $T/recent2/sub/config.yml
zoxide() { print -rl -- $T/recent1 $T/recent2 $T/recent3 $T/gone }

cd $T/w
run zcd deep
check "exact folder name beats partial" "$RC:$PWD" "0:$T/w/proj/deep"

cd $T/w
run zcd NOTES.TXT
check "file: enters its folder, case ignored" "$RC:$PWD" "0:$T/w/proj/deep"

cd $T/w
run zcd target-dir
check "folder inside a recent folder" "$RC:$PWD" "0:$T/recent1/target-dir"

cd $T/w
run zcd config.yml
check "file inside a recent folder" "$RC:$PWD" "0:$T/recent2/sub"

cd $T/w
run zcd recent3
check "recent folder by name" "$RC:$PWD" "0:$T/recent3"

cd $T/w
run zcd targ
check "partial name when no exact one" "$RC:$PWD" "0:$T/recent1/target-dir"

cd $T/w
fzf() { cat > $T/.fzf; tail -1 $T/.fzf }
run zcd src
check "ambiguous: fzf gets every match" \
  "$(cat $T/.fzf)" "$T/w/other/src"$'\n'"$T/w/proj/src"
check "ambiguous: enters the pick" "$RC:$PWD" "0:$T/w/proj/src"

cd $T/w
fzf() { cat >/dev/null; return 130 }
run zcd src
check "fzf cancelled: rc 1, stays" "$RC:$PWD" "1:$T/w"
unfunction fzf

run zcd nope
check "no match: rc 1, stays" "$RC:$PWD:$ERR" \
  "1:$T/w:zcd: nothing named nope here or in recent folders"

run zcd other
check "existing name goes to plain cd" "$RC:$PWD" "0:$T/w/other"
