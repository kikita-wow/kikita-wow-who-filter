"""Compile TOC Lua as 5.1 and run supplied tests with a fresh runtime."""
import argparse
from pathlib import Path
from lupa import lua51
p=argparse.ArgumentParser()
p.add_argument('root')
p.add_argument('--test',action='append',default=[])
a=p.parse_args()
root=Path(a.root).resolve()
tocs=list(root.glob('*.toc'))
assert len(tocs)==1,'Expected one addon TOC'
text=tocs[0].read_text(encoding='utf-8-sig')
assert '## Interface: 30300' in text
runtime=lua51.LuaRuntime(encoding=None)
compile_lua=runtime.eval(b'function(s,n) local f,e=loadstring(s,n); assert(f,e) end')
for line in text.splitlines():
    name=line.strip()
    if not name or name.startswith('#'): continue
    file=root/name.replace('\\','/')
    assert file.is_file(),f'Missing TOC file: {name}'
    if name.endswith('.lua'): compile_lua(file.read_bytes(),str(file).encode())
for test in a.test:
    runtime=lua51.LuaRuntime(encoding=None)
    runtime.globals()[b'arg']=runtime.table_from({1:(root.as_posix()+'/').encode()})
    runtime.execute(Path(test).read_bytes())
print('PASS: TOC and Lua 5.1')
