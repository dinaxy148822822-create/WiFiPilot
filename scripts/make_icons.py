from pathlib import Path
import math,struct,zlib
out=Path(__file__).resolve().parents[1]/'app/Resources';out.mkdir(parents=True,exist_ok=True)
def chunk(t,b):return struct.pack('>I',len(b))+t+b+struct.pack('>I',zlib.crc32(t+b)&0xffffffff)
for size,suffix in [(60,''),(120,'@2x'),(180,'@3x')]:
 rows=[]
 for y in range(size):
  row=bytearray()
  for x in range(size):
   xx=(x+.5)/size; yy=(y+.5)/size; dx=xx-.5;dy=yy-.64;distance=math.hypot(dx,dy)
   ring=any(abs(distance-r)<.022 for r in (.19,.33,.47)) and dy<0 and abs(math.atan2(dx,-dy))<.78
   dot=math.hypot(dx,yy-.68)<.045
   row.extend((255,255,255) if ring or dot else (24,int(100+28*yy),219))
  rows.append(b'\0'+row)
 data=b'\x89PNG\r\n\x1a\n'+chunk(b'IHDR',struct.pack('>IIBBBBB',size,size,8,2,0,0,0))+chunk(b'IDAT',zlib.compress(b''.join(rows),9))+chunk(b'IEND',b'')
 (out/('Icon60'+suffix+'.png')).write_bytes(data)
print('Generated three original Wi-Fi app icons')
