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
  # Use basic grep with POSIX regex - available on all Unix systems
  grep '^[ 	]*[a-zA-Z0-9_-][a-zA-Z0-9_-]*[ 	]*=' "${input}" \
    | sed 's/^[ 	]*\([a-zA-Z0-9_-]*\).*/\1/' \
    | sort \
    | uniq \
    | awk '{if (NR != 1) {printf " # "}; printf "%s", $1}'
}

function format_bib_part_keep_order() {
  local part_file="$1"
  
  # Only process files with more than one line
  if [ $(wc -l < "$part_file") -le 1 ]; then
    return
  fi
  
  # Check if file contains BibTeX entries (starts with @)
  if ! grep -q '^@' "$part_file"; then
    echo "Skipping part (no BibTeX entries): $(head -n 1 "$part_file" 2>/dev/null || echo "$part_file")"
    return
  fi
  
  echo "Formatting part (keep order): $(head -n 1 "$part_file")"
  
  # Not formatting the first line
  head -n 1 "$part_file" > "${part_file}--head.bib"
  echo "" >> "${part_file}--head.bib"
  tail -n +2 "$part_file" > "${part_file}--headless.bib"
  mv "${part_file}--head.bib" "$part_file"
  
  # Apply bibtool formatting without sorting
  bibtool \
    -@ \
    -- 'print.align = 32' \
    -- 'print.align.key = 0' \
    -- 'print.equal.right = off' \
    -- 'pass.comments = on' \
    -- 'print.line.length = 10000' \
    -- 'print.use.tab = off' \
    -- "sort.order = { * = $(bibtool_sort_order "${part_file}--headless.bib") }" \
    -- 'rewrite.rule = {doi# "https?://.*doi.*\.org/\(10\.[0-9]+/.+\)"# "\1"}' \
    "${part_file}--headless.bib" \
    | sed '/./,$!d' \
    >> "$part_file"
  
  echo "" >> "$part_file"
  echo "" >> "$part_file"
  echo "" >> "$part_file"
  
  rm "${part_file}--headless.bib"
}

function format_bib_part_by_category() {
  local part_file="$1"
  
  # Only process files with more than one line
  if [ $(wc -l < "$part_file") -le 1 ]; then
    return
  fi
  
  # Check if file contains BibTeX entries (starts with @)
  if ! grep -q '^@' "$part_file"; then
    echo "Skipping part (no BibTeX entries): $(head -n 1 "$part_file" 2>/dev/null || echo "$part_file")"
    return
  fi
  
  echo "Formatting part (by category): $(head -n 1 "$part_file")"
  
  # Not formatting the first line
  head -n 1 "$part_file" > "${part_file}--head.bib"
  echo "" >> "${part_file}--head.bib"
  tail -n +2 "$part_file" > "${part_file}--headless.bib"
  mv "${part_file}--head.bib" "$part_file"
  
  # Apply bibtool formatting sorted by category then key
  bibtool \
    -@ \
    -s -- "sort.format = {%w(category) %w(\$key)}" \
    -- 'print.align = 32' \
    -- 'print.align.key = 0' \
    -- 'print.equal.right = off' \
    -- 'pass.comments = on' \
    -- 'print.line.length = 10000' \
    -- 'print.use.tab = off' \
    -- "sort.order = { * = $(bibtool_sort_order "${part_file}--headless.bib") }" \
    -- 'rewrite.rule = {doi# "https?://.*doi.*\.org/\(10\.[0-9]+/.+\)"# "\1"}' \
    "${part_file}--headless.bib" \
    | sed '/./,$!d' \
    >> "$part_file"
  
  echo "" >> "$part_file"
  echo "" >> "$part_file"
  echo "" >> "$part_file"
  
  rm "${part_file}--headless.bib"
}

function format_bib_part_by_key() {
  local part_file="$1"
  
  # Only process files with more than one line
  if [ $(wc -l < "$part_file") -le 1 ]; then
    return
  fi
  
  # Check if file contains BibTeX entries (starts with @)
  if ! grep -q '^@' "$part_file"; then
    echo "Skipping part (no BibTeX entries): $(head -n 1 "$part_file" 2>/dev/null || echo "$part_file")"
    return
  fi
  
  echo "Formatting part (by key): $(head -n 1 "$part_file")"
  
  # Not formatting the first line
  head -n 1 "$part_file" > "${part_file}--head.bib"
  echo "" >> "${part_file}--head.bib"
  tail -n +2 "$part_file" > "${part_file}--headless.bib"
  mv "${part_file}--head.bib" "$part_file"
  
  # Apply bibtool formatting sorted by key
  bibtool \
    -@ \
    -s -- "sort.format = {%w(\$key)}" \
    -- 'print.align = 32' \
    -- 'print.align.key = 0' \
    -- 'print.equal.right = off' \
    -- 'pass.comments = on' \
    -- 'print.line.length = 10000' \
    -- 'print.use.tab = off' \
    -- "sort.order = { * = $(bibtool_sort_order "${part_file}--headless.bib") }" \
    -- 'rewrite.rule = {doi# "https?://.*doi.*\.org/\(10\.[0-9]+/.+\)"# "\1"}' \
    "${part_file}--headless.bib" \
    | sed '/./,$!d' \
    >> "$part_file"
  
  echo "" >> "$part_file"
  echo "" >> "$part_file"
  echo "" >> "$part_file"
  
  rm "${part_file}--headless.bib"
}

function format_bib_part_publications() {
  local part_file="$1"
  
  # Only process files with more than one line
  if [ $(wc -l < "$part_file") -le 1 ]; then
    return
  fi
  
  # Check if file contains BibTeX entries (starts with @)
  if ! grep -q '^@' "$part_file"; then
    echo "Skipping part (no BibTeX entries): $(head -n 1 "$part_file" 2>/dev/null || echo "$part_file")"
    return
  fi
  
  echo "Formatting part (publications): $(head -n 1 "$part_file")"
  
  # Not formatting the first line
  head -n 1 "$part_file" > "${part_file}--head.bib"
  echo "" >> "${part_file}--head.bib"
  tail -n +2 "$part_file" > "${part_file}--headless.bib"
  mv "${part_file}--head.bib" "$part_file"
  
  # Substituting each month by a two-digit number for sorting
  local m=1
  for month in $months; do
    local number=$(printf "%02d" "$m")
    sed -i "s/\(^ *month = *\)[{]*$month[}]*, *$/\1$number,/" "${part_file}--headless.bib"
    let m++
  done
  
  # Defining the sort order (same as original bib_format_part_publications)
  # - By key, then firstyear (only to identify it as collection)
  # - If that fails (no firstyear => no collection), by year, then month (2-digit), then booktitle (99 words), then key (2 words, name + year with suffix)
  # - If that fails, then the same but use 13 for the month (in case no month was given)
  # - If that fails, then repeat the last two but use 000 for the booktitle (in case no booktitle is given)
  local sort_key='%w($key) %d(firstyear) # %d(year) %2d(month) %99w(booktitle) %2w($key) # %d(year) %2d(month) 000 %2w($key) # %d(year) 13 %99w(booktitle) %2w($key) # %d(year) 13 000 %2w($key)'
  
  # Apply bibtool formatting
  bibtool \
    -@ \
    -s -- "sort.format = {$sort_key}" \
    -- 'print.align = 32' \
    -- 'print.align.key = 0' \
    -- 'print.equal.right = off' \
    -- 'pass.comments = on' \
    -- 'print.line.length = 10000' \
    -- 'print.use.tab = off' \
    -- "sort.order = { * = $(bibtool_sort_order "${part_file}--headless.bib") }" \
    -- 'rewrite.rule = {doi# "https?://.*doi.*\.org/\(10\.[0-9]+/.+\)"# "\1"}' \
    "${part_file}--headless.bib" \
    | sed '/./,$!d' \
    >> "$part_file"
  
  # Substituting back the months
  m=1
  for month in $months; do
    local number=$(printf "%02d" "$m")
    sed -i "s/\(^ *month = *\)$number, *$/\1$month,/" "$part_file"
    let m++
  done
  
  echo "" >> "$part_file"
  echo "" >> "$part_file"
  echo "" >> "$part_file"
  
  rm "${part_file}--headless.bib"
}

function format_bib() {
  local input="$1"
  
  echo "Formatting: $input"
  
  # Check if file contains %%% delimiters
  if grep -q '^%%%' "$input"; then
    echo "Found %%% delimiters, splitting file into parts"
    
    # Use csplit to split on %%% delimiters
    # Create a temporary directory for parts
    local temp_dir="${input}.parts"
    mkdir -p "$temp_dir"
    
    # Split the file using awk (simpler approach)
    awk '
    BEGIN { 
      part = 0
    }
    /^%%%/ { 
      # Store the delimiter for this part
      delimiter[part] = $0
      part++
      next 
    }
    { 
      # Regular content goes to current part
      filename = "'$temp_dir'/'${input##*/}'--" sprintf("%03d.bib", part)
      print > filename 
    }
    END {
      # Write delimiter file
      for (i = 0; i < part; i++) {
        if (i in delimiter) {
          print delimiter[i] > "'$temp_dir'/delimiters.txt"
        } else {
          print "" > "'$temp_dir'/delimiters.txt"
        }
      }
    }' "$input"
    
    # Format each part based on filename
    local part_files=$(ls "$temp_dir"/${input##*/}--*.bib 2>/dev/null | sort)
    for part_file in $part_files; do
      # Determine formatting function based on input filename
      case "$(basename "$input")" in
        *-data*.bib)
          format_bib_part_by_category "$part_file"
          ;;
        webis-funded-projects*.bib)
          format_bib_part_keep_order "$part_file"
          ;;
        webis-lecturenotes*.bib)
          format_bib_part_keep_order "$part_file"
          ;;
        webis-people*.bib)
          format_bib_part_by_key "$part_file"
          ;;
        webis-publications*.bib)
          format_bib_part_publications "$part_file"
          ;;
        touche-publications*.bib)
          format_bib_part_publications "$part_file"
          ;;
        pan-publications*.bib)
          format_bib_part_publications "$part_file"
          ;;
        webis-theses*.bib)
          format_bib_part_publications "$part_file"
          ;;
        *)
          # Default: sort by key
          format_bib_part_by_key "$part_file"
          ;;
      esac
    done
    
    # Reassemble the file with delimiters
    local part_num=0
    > "$input"  # Clear the file
    
    for part_file in $part_files; do
      # Add delimiter if we have one for this part
      if [ -f "$temp_dir/delimiters.txt" ]; then
        local delimiter_line=$(sed -n "$((part_num + 1))p" "$temp_dir/delimiters.txt")
        if [ -n "$delimiter_line" ]; then
          echo "$delimiter_line" >> "$input"
        fi
      fi
      
      # Add the part content (only add if file exists and has content)
      if [ -f "$part_file" ] && [ -s "$part_file" ]; then
        cat "$part_file" >> "$input"
      fi
      
      part_num=$((part_num + 1))
    done
    
    # Clean up
    rm -f $part_files
    rm -f "$temp_dir/delimiters.txt"
    rmdir "$temp_dir"
  else
    echo "No %%% delimiters found, processing entire file"
    format_single_file "$input"
  fi
  
  echo "Done formatting $input"
}

function format_single_file() {
  local input="$1"
  
  # Determine formatting function based on input filename
  case "$(basename "$input")" in
    *-data*.bib)
      format_single_file_by_category "$input"
      ;;
    webis-funded-projects*.bib)
      format_single_file_keep_order "$input"
      ;;
    webis-lecturenotes*.bib)
      format_single_file_keep_order "$input"
      ;;
    webis-people*.bib)
      format_single_file_by_key "$input"
      ;;
    webis-publications*.bib)
      format_single_file_publications "$input"
      ;;
    touche-publications*.bib)
      format_single_file_publications "$input"
      ;;
    pan-publications*.bib)
      format_single_file_publications "$input"
      ;;
    webis-theses*.bib)
      format_single_file_publications "$input"
      ;;
    *)
      # Default: sort by key
      format_single_file_by_key "$input"
      ;;
  esac
}

function format_single_file_keep_order() {
  local input="$1"
  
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
  
  # Apply bibtool formatting without sorting
  bibtool \
    -@ \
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
}

function format_single_file_by_category() {
  local input="$1"
  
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
  
  # Apply bibtool formatting sorted by category then key
  bibtool \
    -@ \
    -s -- "sort.format = {%w(category) %w(\$key)}" \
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
}

function format_single_file_by_key() {
  local input="$1"
  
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
  
  # Apply bibtool formatting sorted by key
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
}

function format_single_file_publications() {
  local input="$1"
  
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
  
  # Substituting each month by a two-digit number for sorting
  local m=1
  for month in $months; do
    local number=$(printf "%02d" "$m")
    sed -i "s/\(^ *month = *\)[{]*$month[}]*, *$/\1$number,/" "$temp_headless"
    let m++
  done
  
  # Defining the sort order (same as original bib_format_part_publications)
  local sort_key='%w($key) %d(firstyear) # %d(year) %2d(month) %99w(booktitle) %2w($key) # %d(year) %2d(month) 000 %2w($key) # %d(year) 13 %99w(booktitle) %2w($key) # %d(year) 13 000 %2w($key)'
  
  # Apply bibtool formatting
  bibtool \
    -@ \
    -s -- "sort.format = {$sort_key}" \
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
  
  # Substituting back the months
  m=1
  for month in $months; do
    local number=$(printf "%02d" "$m")
    sed -i "s/\(^ *month = *\)$number, *$/\1$month,/" "${input}.formatted"
    let m++
  done
  
  # Clean up
  rm "$temp_headless"
  
  # Replace original file
  mv "${input}.formatted" "$input"
}

# Format the file
format_bib "$input"