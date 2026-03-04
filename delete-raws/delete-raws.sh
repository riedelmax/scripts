#!/usr/bin/env bash
set -euo pipefail

RAWS_DIR=""
JPGS_DIR=""
RAW_EXT=""
JPG_EXT=""
APPLY=false

USAGE="Usage: $0 --raws-dir <path> --jpgs-dir <path> --raw-ext <ext> --jpg-ext <ext> [--apply]"

while [[ $# -gt 0 ]]; do
    case "$1" in
        --raws-dir) RAWS_DIR="$2"; shift 2 ;;
        --jpgs-dir) JPGS_DIR="$2"; shift 2 ;;
        --raw-ext)  RAW_EXT="$2"; shift 2 ;;
        --jpg-ext)  JPG_EXT="$2"; shift 2 ;;
        --apply) APPLY=true; shift ;;
        *)
            echo "Error: unknown argument: $1" >&2
            echo "$USAGE" >&2
            exit 1 ;;
    esac
done

if [[ -z "$RAWS_DIR" || -z "$JPGS_DIR" || -z "$RAW_EXT" || -z "$JPG_EXT" ]]; then
    echo "$USAGE" >&2
    exit 1
fi

if [[ ! -d "$RAWS_DIR" ]]; then
    echo "Error: not a directory: $RAWS_DIR" >&2
    exit 1
fi

if [[ ! -d "$JPGS_DIR" ]]; then
    echo "Error: not a directory: $JPGS_DIR" >&2
    exit 1
fi

# Strip trailing slashes for consistent relative-path computation
RAWS_DIR="${RAWS_DIR%/}"
JPGS_DIR="${JPGS_DIR%/}"

count=0

while IFS= read -r raw_file; do
    # Compute path relative to raws-dir, then derive expected mirrored .jpg path
    rel_path="${raw_file#"$RAWS_DIR"/}"
    base="${rel_path%.*}"
    expected_jpg="$JPGS_DIR/$base.$JPG_EXT"

    if [[ ! -f "$expected_jpg" ]]; then
        if [[ "$APPLY" == true ]]; then
            rm "$raw_file" || { echo "Error: failed to delete $raw_file" >&2; exit 1; }
            echo "Deleted: $raw_file"
        else
            echo "[DRY RUN] $raw_file"
        fi
        count=$((count + 1))
    fi
done < <(find "$RAWS_DIR" -name "*.$RAW_EXT" -type f | sort)

echo ""

if [[ $count -eq 0 ]]; then
    echo "Nothing to delete."
elif [[ "$APPLY" == true ]]; then
    echo "Deleted $count file(s)."
else
    echo "Would delete $count file(s). Re-run with --apply to delete."
fi
