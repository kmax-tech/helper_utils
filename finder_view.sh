#!/bin/bash

# Temporary folder for aliases
DEST="$HOME/Desktop/TempFileView_$(date +%s)"
mkdir "$DEST"

# Add your list of file paths here
FILES=(
  "/Users/max/Downloads/TOUCHE-21-master/touche21-code/organization/email-composer.ipynb"
  "/Users/max/Downloads/sqlpad.k8s.yml"
  "/Users/max/cvsrepo/reviews-in-progress/ArgMining-ACL-25-review/09.pdf"
)

# Create aliases in the temporary folder
for FILE in "${FILES[@]}"; do
  if [ -e "$FILE" ]; then
    osascript -e "tell application \"Finder\" to make alias file to POSIX file \"${FILE}\" at POSIX file \"$DEST\""
  else
    echo "File not found: $FILE"
  fi
done

# Open the folder in Finder
open "$DEST"
