#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"

./sync_posts.sh
python3 publish.py
echo "Published. Commit the posts/ and generated HTML files, then push to main."