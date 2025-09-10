#!/usr/bin/env bash

if [ "$1" == "-h" -o "$1" == "--help" ];then
  echo "Usage: $0 <bibliography-file>"
  exit 1
fi

if [ $# -eq 0 ];then
  echo "Error: Please provide a bibliography file"
  echo "Usage: $0 <bibliography-file>"
  exit 1
fi

input="$1"

if [ ! -f "$input" ];then
  echo "Error: File '$input' not found"
  exit 1
fi

# Check if bibtool is available
if ! command -v bibtool &> /dev/null; then
  echo "Error: bibtool is required but not installed"
  exit 1
fi

# Constants
months="jan feb mar apr may jun jul aug sep oct nov dec"

function bibtool_sort_order() {
  local input="$1"
  if command -v grep >/dev/null 2>&1 && grep --help 2>&1 | grep -q '\-P'; then
    # GNU grep with Perl regex support
    grep -P --text '^\s*[\w-][\w-]*\s*=' "${input}"
  else
    # BSD grep or systems without -P flag
    grep -E '^[[:space:]]*[[:alnum:]_-]+[[:space:]]*=' "${input}"
  fi | sed 's/^[[:space:]]*\([[:alnum:]_-]*\).*/\1/' \
    | sort \
    | uniq \
    | awk '{if (NR != 1) {printf " # "}; printf "%s", $1}'
}

function format_bib() {
  local input="$1"
  
  echo "Formatting: $input"
  
  # Create temporary files
  local temp_headless="${input}.tmp"
  
  # Skip first line if it's a comment, otherwise process entire file
  if head -n 1 "$input" | grep -q '^%'; then
    head -n 1 "$input" > "${input}.formatted"
    echo "" >> "${input}.formatted"
    tail -n +2 "$input" > "$temp_headless"
  else
    cp "$input" "$temp_headless"
    touch "${input}.formatted"
  fi
  
  # Apply bibtool formatting
  bibtool \
    -@ \
    -s -- "sort.format = {%w(\$key)}" \
    -- 'print.align = 32' \
    -- 'print.align.key = 0' \
    -- 'print.equal.right = off' \
    -- 'pass.comments = on' \
    -- 'print.line.length = 10000' \
    -- 'print.use.tab = off' \
    -- "sort.order = { * = $(bibtool_sort_order "$temp_headless") }" \
    -- 'rewrite.rule = {doi# "https?://.*doi.*\.org/\(10\.[0-9]+/.+\)"# "\1"}' \
    "$temp_headless" \
    | sed '/./,$!d' \
    >> "${input}.formatted"
  
  # Clean up
  rm "$temp_headless"
  
  # Replace original file
  mv "${input}.formatted" "$input"
  
  echo "Done formatting $input"
}

# Format the file
format_bib "$input"