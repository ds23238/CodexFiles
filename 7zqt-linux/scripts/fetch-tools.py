#!/usr/bin/env python3
"""Download official packaging tools with fixed hashes. Never trust a moved tag."""
import hashlib
import json
from pathlib import Path
import sys
import urllib.request

root = Path(__file__).resolve().parents[1]
dest = Path(sys.argv[1]) if len(sys.argv) > 1 else root/'work/tools'
dest.mkdir(parents=True, exist_ok=True)
lock = json.loads((root/'packaging/tools.lock.json').read_text())
for name, item in lock.items():
    path = dest/(name+'.AppImage')
    temporary = path.with_suffix('.download')
    if not path.exists():
        try:
            with urllib.request.urlopen(item['url'],timeout=120) as source, temporary.open('wb') as target:
                while block := source.read(1024*1024): target.write(block)
            if hashlib.sha256(temporary.read_bytes()).hexdigest() != item['sha256']:
                raise SystemExit('Hash mismatch: '+name)
            temporary.replace(path)
        finally:
            temporary.unlink(missing_ok=True)
    if hashlib.sha256(path.read_bytes()).hexdigest() != item['sha256']:
        raise SystemExit('Hash mismatch: '+name)
    path.chmod(0o755)
    print(name+': checksum OK')
