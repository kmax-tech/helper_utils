#!/usr/bin/env python3
"""
Script to scan TeX files for non-ISO Latin-1 characters.
Searches recursively through directories and reports problematic characters.
"""

import os
import sys
import argparse
from pathlib import Path

def is_iso_latin1(char):
    """Check if a character is valid in ISO Latin-1 encoding."""
    try:
        char.encode('iso-8859-1')
        return True
    except UnicodeEncodeError:
        return False

COMMON_MOJIBAKE_SEQUENCES = [
    'Ã¤', 'ÃŸ', 'Ã¼', 'Ã¶', 'Ã„', 'Ãœ', 'Ã–', 'Ã ', 'Ã¡', 'Ã©',
    'â€™', 'â€“', 'â€œ', 'â€', 'â€˜', 'â€', 'â€œ', 'â€¢', 'Â', 'Ãª'
]

def detect_mojibake(line):
    """Return a list of suspicious mojibake sequences found in a line."""
    found = []
    for seq in COMMON_MOJIBAKE_SEQUENCES:
        index = line.find(seq)
        if index != -1:
            found.append((seq, index + 1))  # +1 for 1-based column indexing
    return found


def scan_file(file_path):
    """Scan a single file for mojibake (latin-1 decode) and non-ISO Latin-1 chars (utf-8 decode)."""
    problems = []

    # First pass: detect mojibake by decoding as latin-1
    try:
        with open(file_path, 'rb') as f:
            for line_num, raw_line in enumerate(f, 1):
                try:
                    line_latin1 = raw_line.decode('latin-1')
                except UnicodeDecodeError as e:
                    print(f"\n❌ UnicodeDecodeError (latin-1) in {file_path}, line {line_num}: {e}")
                    continue
                mojibake_hits = detect_mojibake(line_latin1)
                for seq, col in mojibake_hits:
                    problems.append({
                        'line': line_num,
                        'column': col,
                        'char': seq,
                        'unicode_name': f"Suspicious sequence '{seq}'",
                        'context': line_latin1.strip()[:50] + ('...' if len(line_latin1.strip()) > 50 else ''),
                        'type': 'mojibake'
                    })
    except Exception as e:
        print(f"⚠️ Error reading {file_path} (latin-1 pass): {e}")
        return []

    # Second pass: detect non-ISO Latin-1 chars by decoding as utf-8
    try:
        with open(file_path, 'rb') as f:
            for line_num, raw_line in enumerate(f, 1):
                try:
                    line_utf8 = raw_line.decode('utf-8')
                except UnicodeDecodeError as e:
                    print(f"\n❌ UnicodeDecodeError (utf-8) in {file_path}, line {line_num}: {e}")
                    continue
                for col_num, char in enumerate(line_utf8, 1):
                    if ord(char) > 0xFF:
                        problems.append({
                            'line': line_num,
                            'column': col_num,
                            'char': char,
                            'unicode_name': f"U+{ord(char):04X}",
                            'context': line_utf8.strip()[:50] + ('...' if len(line_utf8.strip()) > 50 else ''),
                            'type': 'non-latin1-char'
                        })
    except Exception as e:
        print(f"⚠️ Error reading {file_path} (utf-8 pass): {e}")
        return []

    return problems



def find_files_to_check(directory):
    """Find all .tex files in directory recursively."""
    tex_files = []
    path = Path(directory)
    
    for ext in ['*.tex', '*.TEX', '*.bib', '*.cls', '*.md', '*.txt' ]:
        tex_files.extend(path.rglob(ext))
    
    return tex_files

def main():
    parser = argparse.ArgumentParser(description='Scan TeX files for non-ISO Latin-1 characters')
    parser.add_argument('path', nargs='?', default='.', 
                       help='Directory or file to scan (default: current directory)')
    parser.add_argument('-v', '--verbose', action='store_true',
                       help='Show detailed output for each character')
    parser.add_argument('--summary-only', action='store_true',
                       help='Show only summary statistics')
    
    args = parser.parse_args()
    
    # Determine if path is file or directory
    path = Path(args.path)
    if path.is_file():
        if path.suffix.lower() == '.tex':
            files_to_scan = [path]
        else:
            print(f"Error: {path} is not a .tex file")
            sys.exit(1)
    elif path.is_dir():
        files_to_scan = find_files_to_check(path)
        if not files_to_scan:
            print(f"No .tex files found in {path}")
            sys.exit(0)
    else:
        print(f"Error: {path} does not exist")
        sys.exit(1)
    
    total_files = len(files_to_scan)
    files_with_issues = 0
    total_issues = 0
    
    print(f"Scanning {total_files} TeX file{'s' if total_files != 1 else ''}...")
    print("=" * 60)
    
    for file_path in sorted(files_to_scan):
        problems = scan_file(file_path)
        
        if problems:
            files_with_issues += 1
            total_issues += len(problems)
            
            if not args.summary_only:
                print(f"\n📄 {file_path}")
                print(f"Found {len(problems)} non-ISO Latin-1 character{'s' if len(problems) != 1 else ''}:")
                
                for problem in problems:
                    if args.verbose:
                        print(f"  Line {problem['line']}, Col {problem['column']}: "
                              f"'{problem['char']}' ({problem['unicode_name']})")
                        print(f"    Context: {problem['context']}")
                    else:
                        print(f"  Line {problem['line']}: '{problem['char']}' "
                              f"in \"{problem['context']}\"")
    
    # Summary
    print("\n" + "=" * 60)
    print("SUMMARY:")
    print(f"Files scanned: {total_files}")
    print(f"Files with issues: {files_with_issues}")
    print(f"Total non-ISO Latin-1 characters found: {total_issues}")
    
    if total_issues > 0:
        sys.exit(1)
    else:
        print("✅ All files are ISO Latin-1 compatible!")
        sys.exit(0)

if __name__ == "__main__":
    main()