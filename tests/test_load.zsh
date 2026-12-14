# Loader: autoload and the opt-in aliases.

check "no aliases by default" \
  "${aliases[ls]-none} ${aliases[rm]-none}" \
  "none none"

out=$(zsh -f -c "
  ZKIT_OVERRIDE=(ls rm)
  source $ZKIT/zkit.zsh
  print -r -- \$aliases[ls] \$aliases[rm] \${aliases[update]-none}
")
check "override some" "$out" "zls zrm none"

out=$(zsh -f -c "
  ZKIT_OVERRIDE=all
  source $ZKIT/zkit.zsh
  print -r -- \$aliases[ls] \$aliases[rm] \
    \$aliases[update] \$aliases[tags] \$aliases[cd]
")
check "override all" "$out" "zls zrm zupdate ztags zcd"

out=$(zsh -f -c "
  ZKIT_OVERRIDE=(cp)
  source $ZKIT/zkit.zsh
" 2>&1)
check "unknown override warns" \
  "$out" \
  "zkit: unknown ZKIT_OVERRIDE entry: cp"

out=$(zsh -f -c "
  source $ZKIT/zkit.zsh
  print -r -- \$fpath[1]
")
check "functions dir on fpath" "$out" "$ZKIT/functions"

mkdir -p $T/keg1 $T/keg2
cp -R $ZKIT/zkit.zsh $ZKIT/functions $T/keg1/
cp -R $ZKIT/zkit.zsh $ZKIT/functions $T/keg2/
ln -s keg1 $T/opt
out=$(env -u FPATH zsh -f -c "
  source $T/opt/zkit.zsh
  command rm -rf $T/keg1
  ln -sfn keg2 $T/opt
  cd $T
  zls >/dev/null && print ok
" 2>&1)
check "survives the linked dir moving to a new version" "$out" "ok"
