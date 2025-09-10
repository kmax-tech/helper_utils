for f in "$@"
do
    /opt/homebrew/bin/7z x "$f" -o"${f%.*}"
done