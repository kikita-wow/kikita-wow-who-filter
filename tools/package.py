"""Create a deterministic addon ZIP with exactly one addon folder."""
import argparse,zipfile
from pathlib import Path
p=argparse.ArgumentParser();p.add_argument('source');p.add_argument('folder');p.add_argument('output');a=p.parse_args()
source=Path(a.source);project=Path('.')
files=[f for f in source.iterdir() if f.is_file() and f.suffix in ('.lua','.xml','.toc')]
for name in ('Lib','Locales','Media'):
    if (source/name).exists(): files+=list(f for f in (source/name).rglob('*') if f.is_file())
out=Path(a.output);out.parent.mkdir(parents=True,exist_ok=True)
with zipfile.ZipFile(out,'w',compression=zipfile.ZIP_DEFLATED) as z:
    for file in sorted(files):
        entry=zipfile.ZipInfo(a.folder+'/'+file.relative_to(source).as_posix());entry.external_attr=0o100644<<16;entry.compress_type=zipfile.ZIP_DEFLATED
        z.writestr(entry,file.read_bytes())
    entry=zipfile.ZipInfo(a.folder+'/LICENSE');entry.compress_type=zipfile.ZIP_DEFLATED;entry.external_attr=0o100644<<16
    z.writestr(entry,Path('LICENSE').read_bytes())
print(out)
