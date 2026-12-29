"""Pack supplied sprite rectangles as exact RGBA buffers for offline Studio use."""
from pathlib import Path
from compression import zstd
import base64
from PIL import Image

sheets = [Image.open(p) for p in sorted(Path("screenshots/newui").glob("*.png"))]
assert len(sheets)==3 and all(a.size==(1152,864) and a.mode=="RGBA" for a in sheets)
# Sheet number followed by pixel bounds in the original image
bounds = {
 "Shop":(2,16,59,219,280), "Index":(2,240,63,451,281),
 "Battle":(2,471,59,675,281), "Gift":(2,717,61,910,282),
 "Anime":(2,928,67,1139,281), "Lucky":(2,8,315,416,464),
 "Details":(2,428,341,712,440),"Boost":(2,727,324,1136,459),
 "Rush":(2,350,472,782,616),"Gem":(2,19,621,97,697),
 "Range":(2,19,699,91,771),"Cash":(2,12,772,96,857),
 "Cog":(2,318,627,402,709),"Weapon":(2,503,714,651,861),
 "Up":(1,36,146,140,249),"Down":(1,36,608,141,719),
 "Fire":(1,182,251,549,615),"Leave":(1,180,756,440,856),
 "Marker":(1,55,290,117,358),"Settings":(0,691,31,972,127),
 "Close":(0,1025,33,1119,121),"On":(0,704,286,894,380),"Off":(0,912,284,1104,381)
}
out=Path("Assets/HudSprites")
out.mkdir(exist_ok=True)
raw=bytearray()
meta=[]
for name,(sheet,x,y,r,b) in bounds.items():
    w,h=r-x,b-y
    meta.append(f'{name}={{{w},{h},{len(raw)}}}')
    raw.extend(sheets[sheet].crop((x,y,r,b)).tobytes())
encoded=base64.b64encode(zstd.compress(raw,level=10)).decode()
parts=[encoded[i:i+124000] for i in range(0,len(encoded),124000)]
for i,part in enumerate(parts):
    (out/f"Pixels{i}.luau").write_text('return "'+part+'"')
(out/'Layout.luau').write_text('return {'+',\n'.join(meta)+',parts='+str(len(parts))+'}')
print(len(parts),len(raw),len(encoded))
