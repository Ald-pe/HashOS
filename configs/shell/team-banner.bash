# Snippet untuk Bash interaktif.
case $- in
 *i*)
  if [ -r /usr/share/hash-os/banner.txt ]; then
    cat /usr/share/hash-os/banner.txt
  fi
  ;;
esac
