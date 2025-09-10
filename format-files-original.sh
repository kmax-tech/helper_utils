#!/usr/bin/env bash

if [ "$1" == "-h" -o "$1" == "--help" ];then
  echo "Usage: $0 [<bibliographies-file>]"
  exit 1
fi

# Options
source_dir=$(dirname $0)
bib_dir=$source_dir/../bibliographies-webis

# Constants
months="jan feb mar apr may jun jul aug sep oct nov dec"

function bibtool_sort_order() {
  local input="$1"
  grep -P --text '^\s*[\w-][\w-]*\s*=' "${input}" \
    | sed 's/^\s*\([\w-][\w-]*\).*/\1/' \
    | sort \
    | uniq \
    | awk '{if (NR != 1) {printf " # "}; printf "%s", $1}'
}

# Formatting functions
function bib_format_part_generic() {
  local sort_key="$1"
  shift

  local do_sort="-s"
  if [ -z "$sort_key" ];then
    do_sort=""
  fi

  local input
  for input in $@;do
    echo "Formatting part: $(head -n 1 $input)"
    # Not formatting the first line
    head -n 1 $input > "$input--head.bib"
    echo "" >> "$input--head.bib"
    tail -n +2 "$input" > "$input--headless.bib"
    mv "$input--head.bib" $input
    $source_dir/bibtool \
        -@ \
        $do_sort -- "sort.format = {$sort_key}" \
        -- 'print.align = 32' \
        -- 'print.align.key = 0' \
        -- 'print.equal.right = off' \
        -- 'pass.comments = on' \
        -- 'print.line.length = 10000' \
        -- 'print.use.tab = off' \
        -- "sort.order = { * = $(bibtool_sort_order $input--headless.bib) }" \
        -- 'rewrite.rule = {doi# "https?://.*doi.*\.org/\(10\.[0-9]+/.+\)"# "\1"}' \
        "$input--headless.bib" \
      | sed '/./,$!d' \
      >> "$input"
    echo "" >> $input
    echo "" >> $input
    echo "" >> $input
    rm "$input--headless.bib"
  done
}

function bib_format_part_keep_order() {
  local input="$1"
  bib_format_part_generic "" "$input"
}

function bib_format_part_by_category() {
  local input="$1"
  bib_format_part_generic '%w(category) %w($key)' "$input"
}

function bib_format_part_by_key() {
  local input="$1"
  bib_format_part_generic '%w($key)' "$input"
}

function bib_format_part_publications() {
  local input="$1"
  # Substituting each month by a two-digit number
  local m=1
  for month in $months;do
    local number=$(printf "%02d" "$m")
    sed -i "s/\(^ *month = *\)[{]*$month[}]*, *$/\1$number,/" "$input"
    let m++
  done

  # Defining the sort order.
  # - By key, then firstyear (only to identify it as collection)
  # - If that fails (no firstyear => no collection), by year, then month (2-digit), then booktitle (99 words), then key (2 words, name + year with suffix)
  # - If that fails, then the same but use 13 for the month (in case no month was given)
  # - If that fails, then repeat the last two but use 000 for the booktitle (in case no booktitle is given)
  local sort_key='%w($key) %d(firstyear) # %d(year) %2d(month) %99w(booktitle) %2w($key) # %d(year) %2d(month) 000 %2w($key) # %d(year) 13 %99w(booktitle) %2w($key) # %d(year) 13 000 %2w($key)'

  bib_format_part_generic "$sort_key" "$input"

  # Substituting back the months
  m=1
  for month in $months;do
    local number=$(printf "%02d" "$m")
    sed -i "s/\(^ *month = *\)$number, *$/\1$month,/" "$input"
    let m++
  done
}

# Actual execution
function bib_format_generic() {
  local bib_format_part_function="$1"
  local input=$2
  local hash_old="$(sha256sum $bib_dir/$input)"

  echo "---------------------------------------------------"
  echo "Formatting: $input with $bib_format_part_function"
  csplit -z -f "$bib_dir/$input--" -b "%03d.bib" "$bib_dir/$input" '/^%%%/' '{*}' > /dev/zero
  bib_parts=$(ls $bib_dir/$input--* | sort)
  for bib_part in $bib_parts;do
    if [ $(cat $bib_part | wc -l) -gt 1 ];then
      $bib_format_part_function $bib_part
    fi
  done
  cat $bib_parts > $bib_dir/$input
  rm $bib_parts

  local today=$(LC_ALL=C date "+%Y-%m-%d")
  local num_entries=$(cat $bib_dir/$input | grep "^@" | wc -l)
  sed -i "s/^%%% Date\\. \\([^.]*\\)\\..*/%%% Date. \\1. $num_entries entries./" $bib_dir/$input

  local hash_new="$(sha256sum $bib_dir/$input)"
  if [ "$hash_old" != "$hash_new" ];then
    echo "Hash changed for $input, changing date"
    sed -i "s/^%%% Date\\.[^.]*/%%% Date. $today/" $bib_dir/$input
  fi
}

inputs=$@
if [ $# -eq 0 ];then
  inputs=$(ls $bib_dir | grep ".bib$")
fi
for input in $inputs;do
  case "$input" in
    *-data*.bib)
      bib_format_generic bib_format_part_by_category $input
      ;;
    webis-funded-projects*.bib)
      bib_format_generic bib_format_part_keep_order $input
      ;;
    webis-lecturenotes*.bib)
      bib_format_generic bib_format_part_keep_order $input
      ;;
    webis-people*.bib)
      bib_format_generic bib_format_part_by_key $input
      ;;
    webis-publications*.bib)
      bib_format_generic bib_format_part_publications $input
      ;;
    touche-publications*.bib)
      bib_format_generic bib_format_part_publications $input
      ;;
    pan-publications*.bib)
      bib_format_generic bib_format_part_publications $input
      ;;
    webis-theses*.bib)
      bib_format_generic bib_format_part_publications $input
      ;;
  esac
done
