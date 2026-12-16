#!/usr/bin/python3
"""Pack a standalone JS demo into a self-unpacking HTML file.
No eval, dynamic Function, network calls, or external decoder.
Use /usr/bin/python3 pack.py input.js output.html [--fast] [--title "title"].
Pass --html to pack complete HTML verbatim, --ascii for Base64.
"""
import argparse,base64,pathlib,sys,zlib,html,re
try:
    import zopfli.zlib
except ImportError:
    zopfli=None

def bits7(data):
    """Two-byte UTF-8 code points represent an unsafe symbol and its successor."""
    reserved=[0,10,13,39,92]
    out=[]
    n=u=0
    for b in data:
        u|=b<<n
        n+=8
        while n>=7:
            out.append(u&127)
            u>>=7
            n-=7
    if n:out.append(u)
    it=iter(out)
    chars=[]
    for v in it:
        if v in reserved:
            v=128*(1+reserved.index(v))+next(it,0)
        chars.append(chr(v))
    s=''.join(chars)
    assert not re.search('<!--|</script',s,re.I)
    return s,(len(s.encode())*7//8>len(data))

def compress(raw,level):
    if not level or zopfli is None:
        return zlib.compress(raw,9)[2:-4]
    return zopfli.zlib.compress(raw,numiterations=level)[2:-4]

def payload(js,title='CIRRO'):
    head=b'<meta name=viewport content="width=device-width"><body style=margin:0><canvas id=c style=width:100%;height:100%;touch-action:none><script>'
    return (('<title>'+html.escape(title)+'</title>').encode() if title else b'')+head+js.strip()+b'</script>'

def pack(raw,level=60,ascii=False):
    data=compress(raw,level)
    assert zlib.decompress(data,-15)==raw
    if ascii:
        start="<script>"
        uint="Uint8Array.from(atob('"+base64.b64encode(data).decode().rstrip('=')+"'),x=>x.charCodeAt())"
    else:
        text,pop=bits7(data)
        start=("\ufeff<script>i=t=0;b=[];a=x=>{t|=x<<i;i--?(b.push(t),t>>=8):i=7};"
               "for(x of'"+text+"')(n=x.charCodeAt())>127&&a([,0,10,13,39,92][n>>7]),a(n&127);"+("b.pop();" if pop else ""))
        uint="new Uint8Array(b)"
    return (start+"R=Response;new R(new R("+uint+").body.pipeThrough(new DecompressionStream('deflate-raw'))).text().then(s=>{with(document)open(),write(s),close()})</script>").encode()

if __name__=='__main__':
    p=argparse.ArgumentParser()
    p.add_argument('input',type=pathlib.Path)
    p.add_argument('output',type=pathlib.Path)
    p.add_argument('--html',action='store_true')
    p.add_argument('--title',default='CIRRO')
    p.add_argument('--ascii',action='store_true')
    p.add_argument('--fast',action='store_true')
    p.add_argument('--iterations',type=int,default=100)
    a=p.parse_args()
    src=a.input.read_bytes()
    if not a.html: src=payload(src,a.title)
    if zopfli is None and not a.fast:print('Using zlib, run via /usr/bin/python3 with zopfli for best results.',file=sys.stderr)
    result=pack(src,0 if a.fast else a.iterations,a.ascii)
    a.output.write_bytes(result)
    print(f'{len(src)} original HTML bytes -> {len(result)} packed HTML bytes. {4096-len(result)} remaining.')
