"""Build a single, offline-capable 4096-byte WebGL intro."""
from pathlib import Path
import re
from pack import payload,pack,zopfli
if zopfli is None:
    raise SystemExit('Install the Python zopfli package before building.')
src=Path(__file__).resolve().parent/'src'
def read(name):
    return (src/name).read_text().strip()
def program():
    shader=read('valley.frag')
    preamble,body=shader.split('uniform',1)
    body=re.sub(r'\s*([()\[\],;*+=/<>?:{}&|!-])\s*',r'\1','uniform'+body)
    # Equivalent JS identifiers selected for DEFLATE entropy.
    m=dict(zip('ABDFHIKLORSTXYadefhjkstuvwyz','orfAUCtzyqbaVBQYvDhlWweumdIT'))
    # Do not capture the canvas, the GL context, a callback or either loop index.
    assert len(m) == len(set(m.values())) and not set(m.values()).intersection('cpgxni')
    js=read('player.js.in').replace('@A',read('chords.js'))
    js=re.sub(r'(?<![.\w@])([a-zA-Z])(?!\w)',lambda t:m.get(t[1],t[1]),js).replace('@F',preamble+body)
    return re.sub(r'\n *','\n',js).encode()
if __name__=='__main__':
    out=src.parent/'index.html'
    data=min((pack(payload(program()),i) for i in (3,4,12,40,100)),key=len)
    if len(data)>4096:
        raise SystemExit(f'Over budget by {len(data)-4096} bytes')
    out.write_bytes(data)
    print(f'{len(data)} bytes ({4096-len(data)} spare)')
