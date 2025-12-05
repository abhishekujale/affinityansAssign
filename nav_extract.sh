#!/usr/bin/env bash
# nav_extract.sh
# Usage: ./nav_extract.sh NAVAll.txt output.tsv
# Parses AMFI's NAVAll.txt and extracts "Scheme Name" and "Net Asset Value" fields into a TSV.
# The format of NAVAll.txt (as served at amfiindia.com/spages/NAVAll.txt) is a pipe-separated file.
# Example line (fields separated by ';' or '|', depending on the source):
# Scheme Code;Scheme Name;ISIN Div Payout/ISIN Growth;Net Asset Value;Date;...

set -euo pipefail

if [ "$#" -lt 1 ]; then
  echo "Usage: $0 NAVAll.txt [output.tsv]" >&2
  exit 2
fi

INPUT="$1"
OUTPUT="${2:-nav_output.tsv}"

# Try to detect delimiter (| or ;)
DELIM="|"
if head -n 1 "$INPUT" | grep -q ";"; then
  DELIM=";"
fi

# The NAVAll.txt commonly has a header and then pipe/semicolon separated rows.
# We'll attempt to parse robustly by splitting lines and extracting fields by position.
# Typical AMFI NAVAll columns (observed variants): Scheme Code;Scheme Name;ISIN Div Payout/ISIN Growth;Net Asset Value;Date;Repurchase Price;Sale Price;...

awk -v FS="$DELIM" -v OFS="\t" '
NR==1 {
  # detect header and locate fields (case-insensitive)
  for (i=1;i<=NF;i++) {
    h = tolower($i)
    if (h ~ /scheme name/) scheme_name_col = i
    if (h ~ /net asset value/ || h ~ /nav/) nav_col = i
  }
  # if not found, try some common positions (fallback)
  if (!scheme_name_col) scheme_name_col = 2
  if (!nav_col) nav_col = 4
  print "Scheme Name", "Net Asset Value" > "/dev/stderr"
}
NR>1 {
  # trim whitespace
  gsub(/^ +| +$/, "", $scheme_name_col)
  gsub(/^ +| +$/, "", $nav_col)
  print $scheme_name_col, $nav_col
}' "$INPUT" > "$OUTPUT"

echo "Wrote output to $OUTPUT"
