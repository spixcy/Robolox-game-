from pathlib import Path
from compression import zstd
import json,base64,struct
from PIL import Image
import sys
name=sys.argv[1] if len(sys.argv)>1 else 'Sunleaf'
path=Path('Assets/Meshes')/name
with (path/f'{name}.glb').open('rb') as f:
 f.seek(12);n,t=struct.unpack('<II',f.read(8));g=json.loads(f.read(n));f.read(8);data=f.read()
def stream(i,fmt):
 v=g['bufferViews'][i];off=v.get('byteOffset',0)
 return list(struct.iter_unpack('<'+fmt,data[off:off+v['byteLength']]))
pos=stream(0,'fff');uv=stream(2,'ff')
buf=bytearray()
for (i,) in stream(3,'H'):
 buf+=struct.pack('<hhhHH',*[round(x*4096) for x in pos[i]],*[round(x*65535) for x in uv[i]])
def encode(x):return base64.b64encode(zstd.compress(bytes(x),level=13)).decode()
tex=Image.open(path/f'{name}.png').convert('RGBA')
s='return {"'+encode(buf)+'","'+encode(tex.tobytes())+'"}'
(path/'Atlas.luau').write_text(s)
print(len(s))
